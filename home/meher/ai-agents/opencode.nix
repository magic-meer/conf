{ osConfig, lib, pkgs, ... }:
let
  # Drop the bundled Playwright browsers (~500 MiB) and drive the system
  # Chromium via --executable-path instead. The wrapper also skips host
  # requirement checks that assume Playwright's own browser download.
  playwrightMcp = pkgs.playwright-mcp.overrideAttrs (_: {
    postInstall = ''
      wrapProgram $out/bin/playwright-mcp \
        --set-default PLAYWRIGHT_MCP_BROWSER chromium \
        --set PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS 1 \
        --run 'if [ -z "$PLAYWRIGHT_MCP_USER_DATA_DIR" ]; then export PLAYWRIGHT_MCP_ISOLATED=1; fi'
    '';
  });
in {
  stylix.targets.opencode.enable = false;

  programs.mcp = {
    enable = true;
    servers.playwright = {
      command = lib.getExe playwrightMcp;
      args = [
        "--headless"
        "--executable-path"
        (lib.getExe pkgs.chromium)
      ];
    };
  };

  programs.opencode = {
    enable = false;
    enableMcpIntegration = true;

    # Wrap opencode CLI so it inherits agenix secrets without globalizing them to your shell
    package = pkgs.writeShellScriptBin "opencode" ''
      if [ -f "${osConfig.age.secrets.opencode-server-pass.path}" ]; then
        set -a
        . "${osConfig.age.secrets.opencode-server-pass.path}"
        set +a
      fi
      exec ${pkgs.opencode}/bin/opencode "$@"
    '';

    tui = {
      theme = "system";
    };

    settings = {
      server = {
        port = osConfig.services.opencode.port;
        hostname = "0.0.0.0";
      };

      # Use Fish shell for terminal and bash tool execution
      shell = "${pkgs.fish}/bin/fish";

      # Permissions configuration
      permission = {
        read = "allow";
        grep = "allow";
        glob = "allow";
        list = "allow";
        edit = "allow";
        bash = "allow";
        task = "allow";
        external_directory = "ask";
      };

      # Built-in Tools
      tools = {
        bash = true;
        edit = true;
        read = true;
        glob = true;
        grep = true;
        list = true;
        webfetch = true;
        websearch = true;
      };

      plugin = [ "@dietrichgebert/ponytail" ];
    };

    extraPackages = with pkgs; [
      fish
      git
      ripgrep
      fd
      jq
      curl
    ];

    web = {
      enable = true;
      environmentFile = osConfig.age.secrets.opencode-server-pass.path;
    };
  };
}
