{ config, inputs, lib, pkgs, ... }:

let
  # Toggle this to `true` when Claude Code (`claude`) is installed to enable
  # LifeOS always-on hooks, settings.json integration, and the `lifeos` launcher alias.
  enableClaudeHooks = false;

  lifeosSkillsDir = "${inputs.lifeos}/LifeOS/install/skills";
  skillEntries = builtins.readDir lifeosSkillsDir;
  lifeosSkills = lib.filterAttrs (_: type: type == "directory") skillEntries;

  mapLifeosSkillsToTool = basePath:
    lib.mapAttrs' (name: _: {
      name = "${basePath}/skills/${name}";
      value = { source = "${lifeosSkillsDir}/${name}"; };
    }) lifeosSkills;

  lifeosAgentsMd = ''
    # LifeOS — AI Harness Routing Table

    LifeOS is installed on this machine. Follow the constitutional rules, response format, and TELOS/Algorithm workflow when operating in LifeOS context.

    - **System Prompt (Constitution):** `${config.home.homeDirectory}/.claude/LIFEOS/LIFEOS_SYSTEM_PROMPT.md`
    - **Architecture Summary:** `${config.home.homeDirectory}/.claude/LIFEOS/DOCUMENTATION/ARCHITECTURE_SUMMARY.md`
    - **Personal USER Tree (`LIFEOS_CONFIG_DIR`):** `${config.home.homeDirectory}/.config/LIFEOS/USER` (linked at `${config.home.homeDirectory}/.claude/LIFEOS/USER`)
      - `TELOS/PRINCIPAL_TELOS.md`
      - `PRINCIPAL/PRINCIPAL_IDENTITY.md`
      - `DIGITAL_ASSISTANT/DA_IDENTITY.md`
      - `PROJECTS.md`
      - `CONFIG/OPERATIONAL_PREFERENCES.md`
    - **Pulse Dashboard:** `http://127.0.0.1:31337`
    - **LifeOS Skill:** Use the `LifeOS` skill (`setup`, `interview`, `doctor`, `update`, `uninstall`, `report`) for LifeOS operations.
  '';
in
{
  home.file =
    # Antigravity (agy)
    (mapLifeosSkillsToTool ".gemini/config") //
    { ".gemini/config/AGENTS.md".text = lifeosAgentsMd; } //

    # OpenCode
    (mapLifeosSkillsToTool ".opencode") //
    (mapLifeosSkillsToTool ".config/opencode") //
    { ".config/opencode/AGENTS.md".text = lifeosAgentsMd; } //

    # Hermes
    (mapLifeosSkillsToTool ".hermes") //

    # Standard .agents directory for future AI agents
    (mapLifeosSkillsToTool ".agents") //
    { ".agents/AGENTS.md".text = lifeosAgentsMd; };

  # Declarative Pulse background service (127.0.0.1:31337)
  systemd.user.services.lifeos-pulse = {
    Unit = {
      Description = "LifeOS Pulse — unified daemon (cron, voice, observability, hooks)";
      After = [ "network.target" ];
    };
    Service = {
      Type = "simple";
      ExecStart = "${pkgs.bun}/bin/bun run pulse.ts";
      WorkingDirectory = "${config.home.homeDirectory}/.claude/LIFEOS/PULSE";
      Restart = "on-failure";
      RestartSec = 30;
      TimeoutStopSec = 5;
      Environment = [
        "HOME=${config.home.homeDirectory}"
        "LIFEOS_CONFIG_DIR=${config.home.homeDirectory}/.config/LIFEOS"
        "PATH=${config.home.homeDirectory}/.bun/bin:/etc/profiles/per-user/${config.home.username}/bin:/run/current-system/sw/bin"
      ];
    };
    Install = {
      WantedBy = [ "default.target" ];
    };
  };

  # Claude Code always-on hooks & constitution launcher (disabled until enableClaudeHooks = true)
  programs.fish.shellAliases = lib.mkIf enableClaudeHooks {
    lifeos = "${pkgs.bun}/bin/bun ${config.home.homeDirectory}/.claude/LIFEOS/TOOLS/lifeos.ts -s ${config.home.homeDirectory}/.claude/LIFEOS/LIFEOS_SYSTEM_PROMPT.md";
  };

  home.activation.lifeosClaudeHooks = lib.mkIf enableClaudeHooks (lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    export PATH="${pkgs.bun}/bin:${pkgs.git}/bin:$PATH"
    SKILL_DIR="${inputs.lifeos}/LifeOS"
    ${pkgs.bun}/bin/bun "$SKILL_DIR/Tools/InstallSettings.ts" --apply --config-root "${config.home.homeDirectory}/.claude" --skill-root "$SKILL_DIR"
    ${pkgs.bun}/bin/bun "$SKILL_DIR/Tools/InstallHooks.ts" --apply --config-root "${config.home.homeDirectory}/.claude" --skill-root "$SKILL_DIR"
    ${pkgs.bun}/bin/bun "$SKILL_DIR/Tools/ActivateImports.ts" --apply --config-root "${config.home.homeDirectory}/.claude" --skill-root "$SKILL_DIR"
  '');
}
