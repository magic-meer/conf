{
  description = "Yet another dumb things of mine";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Separate unstable input for fast-moving apps (update independently via `nix flake update nixpkgs-bleeding`)
    nixpkgs-bleeding.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Stable fallback
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.05";

    niri.url = "github:sodiboo/niri-flake";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

      stylix = {
         url = "github:nix-community/stylix";
         inputs.nixpkgs.follows = "nixpkgs";
      };

    nixvim = {
      url = "github:nix-community/nixvim";
      # inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
            nixpkgs.follows = "nixpkgs";
            home-manager.follows = "home-manager";
         };
    };

    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # opencode.url = "github:Hy4ri/opencode-flake";
    # opencode.inputs.nixpkgs.follows = "nixpkgs";
    #
    # zapfast.url = "github:crmne/zapfast";
    # zapfast.inputs.nixpkgs.follows = "nixpkgs";

    # antigravity-nix = {
    #   url = "github:jacopone/antigravity-nix";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };
    #
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
   };

    nix-cursors.url = "github:LilleAila/nix-cursors";

    herdr = {
      url = "github:herdrdev/herdr-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

      twindesk.url = "github:InukaAsith/TwinDesk";

    superpowers = { url = "github:obra/superpowers"; flake = false; };
     ponytail = { url = "github:DietrichGebert/ponytail"; flake = false; };
     impeccable = { url = "github:pbakaus/impeccable"; flake = false; };
     linkedin-agent = { url = "github:Jakeschincariol/linkedin-agent-skill"; flake = false; };
     qpdf-pdf-ops = { url = "github:idinging/qpdf-pdf-ops"; flake = false; };
     emil-skills = { url = "github:emilkowalski/skills"; flake = false; };
     taste-skill = { url = "github:Leonxlnx/taste-skill"; flake = false; };
     lifeos = { url = "github:danielmiessler/LifeOS/v8.761.0"; flake = false; };
   };


  outputs = {
     self,
     nixpkgs,
     nixpkgs-bleeding,
     home-manager,
     nixvim,
      agenix,
      zen-browser,
      firefox-addons,
      niri,
      stylix,
      nix-cursors,
      herdr,
      twindesk,
  ...
}@inputs:
    let
      system = "x86_64-linux";
      systemName = "jinnnn";
      userName = "meher";
    in {
      nixosConfigurations.${systemName} = nixpkgs.lib.nixosSystem {
        inherit system;

        specialArgs = {
          inherit inputs userName systemName;
        };

        modules = [
          {
            nixpkgs.overlays = [
              (final: prev:
                let
                  bleeding = import inputs.nixpkgs-bleeding {
                    inherit (prev.stdenv.hostPlatform) system;
                    config.allowUnfree = true;
                  };
                in {
                  inherit (bleeding)
                    opencode
                    antigravity-cli
                    zapfast;
                }
              )
            ];
          }
          ./system/${systemName}/default.nix
          home-manager.nixosModules.home-manager
          agenix.nixosModules.default
               stylix.nixosModules.stylix
               twindesk.nixosModules.default

          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = {inherit inputs;};
              users.${userName} = import ./home/${userName};
              backupFileExtension = "home.backup";
            };
          }
        ];
      };
    };
}
