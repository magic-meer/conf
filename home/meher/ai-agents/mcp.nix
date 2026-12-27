{ osConfig, config, lib, pkgs, ... }:
let
  # Reads a token from system agenix at runtime (or env fallback) so secrets never enter /nix/store.
  mkTokenSetup = { name, varName, secretAttr }: ''
    token="''${${varName}:-}"
    if [ -r "${osConfig.age.secrets.${secretAttr}.path}" ]; then
      token="$(${pkgs.coreutils}/bin/tr -d '\r\n' < "${osConfig.age.secrets.${secretAttr}.path}")"
      token="''${token#${varName}=}"
    fi
    if [ -z "$token" ]; then
      echo "${name}: missing ${varName} (check ${osConfig.age.secrets.${secretAttr}.path})" >&2
      exit 1
    fi
  '';

  githubMcp = pkgs.writeShellScriptBin "github-mcp" ''
    ${mkTokenSetup {
      name = "github-mcp";
      varName = "GITHUB_PERSONAL_ACCESS_TOKEN";
      secretAttr = "github-mcp-token";
    }}
    export GITHUB_PERSONAL_ACCESS_TOKEN="$token"
    exec ${lib.getExe pkgs.github-mcp-server} stdio "$@"
  '';

  # Direct Streamable HTTP <-> stdio bridge so Authorization: Bearer is always sent
  # (mcp-remote drops/overrides static auth headers when a server advertises OAuth).
  kaggleBridge = pkgs.writeText "kaggle-mcp-bridge.js" ''
    const url = "https://www.kaggle.com/mcp";
    const rawToken = (process.env.KAGGLE_API_TOKEN || "").trim();
    let authHeader = "";
    if (rawToken.startsWith("{")) {
      const parsed = JSON.parse(rawToken);
      const key = (parsed.key || "").trim();
      if (key.startsWith("KGAT_")) {
        authHeader = "Bearer " + key;
      } else if (parsed.username && key) {
        authHeader = "Basic " + Buffer.from(`''${parsed.username}:''${key}`).toString("base64");
      } else if (key) {
        authHeader = "Bearer " + key;
      }
    } else if (rawToken) {
      authHeader = "Bearer " + rawToken;
    }
    if (!authHeader) {
      console.error("kaggle-mcp: empty or invalid KAGGLE_API_TOKEN");
      process.exit(1);
    }

    let sessionId = null;
    let initPromise = Promise.resolve();
    const inFlight = new Set();

    function emitJson(objOrStr) {
      const line = typeof objOrStr === "string"
        ? JSON.stringify(JSON.parse(objOrStr))
        : JSON.stringify(objOrStr);
      process.stdout.write(line + "\n");
    }

    function emitSseBlock(block) {
      const data = block
        .split("\n")
        .filter((l) => l.startsWith("data:"))
        .map((l) => l.slice(5).trimStart())
        .join("\n")
        .trim();
      if (!data) return;
      try {
        emitJson(data);
      } catch (err) {
        console.error("kaggle-mcp: ignoring non-JSON SSE payload:", err);
      }
    }

    async function handleMessage(rawLine) {
      let msg;
      try {
        msg = JSON.parse(rawLine);
      } catch (err) {
        console.error("kaggle-mcp: invalid JSON on stdin:", err);
        return;
      }

      const headers = {
        "Authorization": authHeader,
        "Content-Type": "application/json",
        "Accept": "application/json, text/event-stream",
      };
      if (sessionId) headers["Mcp-Session-Id"] = sessionId;

      let res;
      try {
        res = await fetch(url, { method: "POST", headers, body: rawLine });
      } catch (err) {
        if ("id" in msg && msg.id !== undefined) {
          emitJson({ jsonrpc: "2.0", id: msg.id, error: { code: -32000, message: String(err) } });
        } else {
          console.error("kaggle-mcp: fetch error:", err);
        }
        return;
      }

      const sid = res.headers.get("mcp-session-id");
      if (sid) sessionId = sid;

      if (res.status === 202 || res.status === 204) return;

      if (!res.ok) {
        const body = await res.text().catch(() => "");
        if ("id" in msg && msg.id !== undefined) {
          emitJson({
            jsonrpc: "2.0",
            id: msg.id,
            error: { code: -32000, message: `HTTP ''${res.status}: ''${body}` },
          });
        } else {
          console.error(`kaggle-mcp: HTTP ''${res.status}: ''${body}`);
        }
        return;
      }

      const ct = res.headers.get("content-type") || "";
      if (ct.includes("text/event-stream") && res.body) {
        const reader = res.body.getReader();
        const decoder = new TextDecoder();
        let buf = "";
        while (true) {
          const { done, value } = await reader.read();
          if (done) break;
          buf += decoder.decode(value, { stream: true }).replace(/\r\n/g, "\n");
          let sep;
          while ((sep = buf.indexOf("\n\n")) !== -1) {
            emitSseBlock(buf.slice(0, sep));
            buf = buf.slice(sep + 2);
          }
        }
        if (buf.trim()) emitSseBlock(buf);
      } else {
        const text = (await res.text()).trim();
        if (text) emitJson(text);
      }
    }

    const decoder = new TextDecoder();
    let stdinBuf = "";
    for await (const chunk of Bun.stdin.stream()) {
      stdinBuf += decoder.decode(chunk, { stream: true });
      let nl;
      while ((nl = stdinBuf.indexOf("\n")) !== -1) {
        const line = stdinBuf.slice(0, nl).trim();
        stdinBuf = stdinBuf.slice(nl + 1);
        if (!line) continue;
        let isInit = false;
        try { isInit = JSON.parse(line).method === "initialize"; } catch {}
        const task = (isInit ? (initPromise = handleMessage(line)) : initPromise.then(() => handleMessage(line)))
          .finally(() => inFlight.delete(task));
        inFlight.add(task);
      }
    }
    const last = stdinBuf.trim();
    if (last) {
      const task = initPromise.then(() => handleMessage(last)).finally(() => inFlight.delete(task));
      inFlight.add(task);
    }
    await Promise.allSettled(inFlight);
  '';

  kaggleMcp = pkgs.writeShellScriptBin "kaggle-mcp" ''
    ${mkTokenSetup {
      name = "kaggle-mcp";
      varName = "KAGGLE_API_TOKEN";
      secretAttr = "kaggle-mcp-token";
    }}
    export KAGGLE_API_TOKEN="$token"
    exec ${lib.getExe pkgs.bun} run ${kaggleBridge} "$@"
  '';

  # Drive system Chromium instead of downloading Playwright's bundled browsers.
  playwrightMcp = pkgs.playwright-mcp.overrideAttrs (_: {
    postInstall = ''
      wrapProgram $out/bin/playwright-mcp \
        --set-default PLAYWRIGHT_MCP_BROWSER chromium \
        --set PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS 1 \
        --run 'if [ -z "$PLAYWRIGHT_MCP_USER_DATA_DIR" ]; then export PLAYWRIGHT_MCP_ISOLATED=1; fi'
    '';
  });

  enabledServers =
    let
      active = lib.filterAttrs (_: cfg: !(cfg.disabled or false)) config.programs.mcp.servers;
    in
    lib.mapAttrs (_: cfg:
      { inherit (cfg) command; }
      // lib.optionalAttrs (cfg ? args && cfg.args != [ ]) { inherit (cfg) args; }
      // lib.optionalAttrs (cfg ? env && cfg.env != { }) { inherit (cfg) env; }
    ) active;

  mcpServersJsonFile = pkgs.writeText "agent-mcp-servers.json" (builtins.toJSON enabledServers);

  syncPython = pkgs.python3.withPackages (ps: [ ps.pyyaml ps.tomlkit ]);

  syncScript = pkgs.writeScript "sync-agent-mcp.py" ''
    import json
    import sys
    from pathlib import Path
    import tomlkit
    import yaml

    servers = json.loads(Path(sys.argv[1]).read_text())
    home = Path.home()

    # Hermes (~/.hermes/config.yaml)
    hermes_cfg = home / ".hermes" / "config.yaml"
    hermes_cfg.parent.mkdir(parents=True, exist_ok=True)
    hermes_data = yaml.safe_load(hermes_cfg.read_text()) if hermes_cfg.exists() else {}
    if not isinstance(hermes_data, dict):
        hermes_data = {}
    hermes_data["mcp_servers"] = servers
    hermes_cfg.write_text(yaml.safe_dump(hermes_data, sort_keys=False))

    # Codex (~/.codex/config.toml)
    codex_cfg = home / ".codex" / "config.toml"
    codex_cfg.parent.mkdir(parents=True, exist_ok=True)
    codex_text = codex_cfg.read_text() if codex_cfg.exists() else ""
    codex_doc = tomlkit.parse(codex_text) if codex_text.strip() else tomlkit.document()
    codex_doc["mcp_servers"] = servers
    codex_cfg.write_text(tomlkit.dumps(codex_doc))

    # Claude Code (~/.claude.json) when not managed by programs.claude-code
    if sys.argv[2] == "1":
        claude_cfg = home / ".claude.json"
        claude_text = claude_cfg.read_text() if claude_cfg.exists() else ""
        claude_data = json.loads(claude_text) if claude_text.strip() else {}
        if not isinstance(claude_data, dict):
            claude_data = {}
        claude_data["mcpServers"] = servers
        claude_cfg.write_text(json.dumps(claude_data, indent=2) + "\n")
  '';
in
{
  programs.mcp = {
    enable = true;
    servers = {
      github = {
        command = lib.getExe githubMcp;
      };
      kaggle = {
        command = lib.getExe kaggleMcp;
      };
      playwright = {
        command = lib.getExe playwrightMcp;
        args = [
          "--headless"
          "--executable-path"
          (lib.getExe pkgs.chromium)
        ];
      };
      obscura = {
        command = lib.getExe pkgs.obscura;
        args = [ "mcp" "--stealth" ];
      };
      # Bridges a local agent to a Colab session open in the browser.
      # Pinned to v1.0.2 (commit) so uvx cannot silently pull a newer ref.
      colab = {
        command = lib.getExe' pkgs.uv "uvx";
        args = [
          "--from"
          "git+https://github.com/googlecolab/colab-mcp@b85ab6ec5206e06fdd289ff4ff3f9c4ee767b422"
          "colab-mcp"
        ];
      };
    };
  };

  home.file =
    # Antigravity (agy / antigravity-cli)
    {
      ".gemini/config/mcp_config.json".text = builtins.toJSON {
        mcpServers = enabledServers;
      };
    }
    # OpenCode (when not managed via programs.opencode)
    // lib.optionalAttrs (!(config.programs.opencode.enable or false)) {
      ".config/opencode/opencode.json".text = builtins.toJSON {
        "$schema" = "https://opencode.ai/config.json";
        # OpenCode plugins. OpenCode fetches each npm package and installs its
        # deps into ~/.cache/opencode/packages/ on startup.
        # opencode-parser: parse any file (PDF, DOCX, XLSX, PPTX, images, …)
        # context-mode: keeps tool output out of the context window (local index)
        plugins = [ "opencode-parser@2.0.1" "context-mode@2.2.25" ];
        mcp = lib.mapAttrs (_: cfg:
          {
            type = "local";
            command = [ cfg.command ] ++ (cfg.args or [ ]);
            enabled = true;
          }
          // lib.optionalAttrs (cfg ? env) { environment = cfg.env; }
        ) enabledServers;
      };
    };

  # Sync MCP definitions into agents whose config files also hold mutable runtime state
  home.activation.syncAgentMcpConfigs = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    ${syncPython}/bin/python3 ${syncScript} ${mcpServersJsonFile} ${
      if (config.programs.claude-code.enable or false) then "0" else "1"
    }
  '';
}
