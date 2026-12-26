{ osConfig, pkgs, ... }:
{
  stylix.targets.opencode.enable = false;

  programs.opencode = {
    enable = false;
    enableMcpIntegration = true;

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
      enable = false;
    };
  };
}
