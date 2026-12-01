{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    # Optional pinned nixpkgs snapshot for temporary package overrides.
    # nixpkgs-pinned.url = "github:NixOS/nixpkgs/28c07e02cb6612f1290146539d60c520bd22593a";
    sops-nix.url = "github:Mic92/sops-nix";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-homebrew = {
      url = "github:zhaofengli-wip/nix-homebrew";
    };
    homebrew-bundle = {
      url = "github:homebrew/homebrew-bundle";
      flake = false;
    };
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
  };

  outputs =
    {
      self,
      ...
    }@inputs:
    let
      inherit (inputs.nixpkgs) lib;

      overlays = import ./overlays {
        inherit inputs lib;
      };

      mkPkgs =
        system:
        import inputs.nixpkgs {
          inherit system;
          config.allowUnfree = true;
          inherit overlays;
        };

      paths = {
        dotfiles = "${self.outPath}/artefacts";
        modules = "${self.outPath}/modules";
        scripts = "${self.outPath}/scripts";
      };

      versions = {
        homeState = "26.05";
      };

      hosts = {
        darwin = {
          system = "aarch64-darwin";
          user = "jhony";
          homeDir = "/Users/jhony";
          usePersonalSecrets = true;
        };
        ubuntu-work = {
          system = "x86_64-linux";
          user = "jangulo";
          homeDir = "/home/jangulo";
          usePersonalSecrets = false;
        };
        arch = {
          system = "x86_64-linux";
          user = "leohj";
          homeDir = "/home/leohj";
          usePersonalSecrets = true;
        };
      };

      mkHome =
        _: cfg:
        inputs.home-manager.lib.homeManagerConfiguration {
          pkgs = mkPkgs cfg.system;
          extraSpecialArgs = {
            inherit (cfg) user homeDir usePersonalSecrets;
            inherit inputs paths versions;
          };
          modules = [
            (
              { ... }:
              {
                home.username = cfg.user;
                home.homeDirectory = cfg.homeDir;
                home.stateVersion = versions.homeState;
              }
            )
            ./modules/shared/home-manager.nix
          ];
        };
    in
    {
      homeConfigurations = lib.mapAttrs mkHome hosts;

      darwinConfigurations.darwin = inputs.darwin.lib.darwinSystem {
        inherit (hosts.darwin) system;
        specialArgs = {
          inherit inputs paths versions;
          inherit (hosts.darwin) user homeDir usePersonalSecrets;
          userIsAdmin = true;
        };
        modules = [
          {
            nixpkgs = {
              inherit overlays;
              config.allowUnfree = true;
            };
          }
          inputs.home-manager.darwinModules.home-manager
          inputs.nix-homebrew.darwinModules.nix-homebrew
          ./modules/darwin
        ];
      };
    };
}
