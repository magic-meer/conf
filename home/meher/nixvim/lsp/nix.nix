{ pkgs, ... }:
{
  plugins.lsp.servers.nixd = {
    enable = true;
    package = pkgs.nixd;

    autostart = true;

    filetypes = [ "nix" ];

    rootMarkers = [ "flake.nix" ".git" ];

    settings = {
      nixpkgs = {
        expr = "import (builtins.getFlake (toString ./.)).inputs.nixpkgs { }";
      };

      formatting = {
        command = [ "${pkgs.nixfmt}/bin/nixfmt" ];
      };

      options = {
        nixos = {
          expr = "(builtins.getFlake (toString ./.)).nixosConfigurations.jinnnn.options";
        };

        home-manager = {
          expr = "(builtins.getFlake (toString ./.)).nixosConfigurations.jinnnn.options.home-manager.users.type.getSubOptions []";
        };
      };
    };

    extraOptions = {
      "offset_encoding" = "utf-8";
    };
  };
}
