{
  description = "Yet another dumb things of mine";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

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
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-cursors = {
      url = "github:LilleAila/nix-cursors";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    herdr = {
      url = "github:herdrdev/herdr-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    twindesk = {
      url = "github:InukaAsith/TwinDesk";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    superpowers = { url = "github:obra/superpowers"; flake = false; };
    ponytail = { url = "github:DietrichGebert/ponytail"; flake = false; };
    impeccable = { url = "github:pbakaus/impeccable"; flake = false; };
    linkedin-agent = { url = "github:Jakeschincariol/linkedin-agent-skill"; flake = false; };
    qpdf-pdf-ops = { url = "github:idinging/qpdf-pdf-ops"; flake = false; };
    emil-skills = { url = "github:emilkowalski/skills"; flake = false; };
    taste-skill = { url = "github:Leonxlnx/taste-skill"; flake = false; };
  };

  outputs = inputs @ {
    nixpkgs,
    home-manager,
    agenix,
    stylix,
    twindesk,
    ...
  }:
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
          ./system/${systemName}/default.nix
          home-manager.nixosModules.home-manager
          agenix.nixosModules.default
          stylix.nixosModules.stylix
          twindesk.nixosModules.default

          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              extraSpecialArgs = { inherit inputs; };
              users.${userName} = import ./home/${userName};
              backupFileExtension = "home.backup";
            };
          }
        ];
      };
    };
}
