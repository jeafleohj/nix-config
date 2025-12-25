{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nixpkgs-master.url = "github:NixOS/nixpkgs/c5dc5afcdd33fc0261d22831c1c9f0243a18b073";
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
      overlays = [
        inputs.rust-overlay.overlays.default
        (
          final: prev:
          let
            master = import inputs.nixpkgs-master {
              system = final.stdenv.hostPlatform.system;
              config.allowUnfree = true;
              overlays = [ ];
            };
          in
          {
            codex = master.codex;
          }
        )
      ];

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

      hosts = {
        darwin = {
          system = "aarch64-darwin";
          user = "jhony";
          homeDir = "/Users/jhony";
        };
        linux = {
          system = "x86_64-linux";
          user = "jhony";
          homeDir = "/home/jhony";
        };
      };

      mkHome =
        name: cfg:
        inputs.home-manager.lib.homeManagerConfiguration {
          pkgs = mkPkgs cfg.system;
          extraSpecialArgs = {
            inherit (cfg) user homeDir;
            inherit paths;
          };
          modules = [
            (
              { ... }:
              {
                home.username = cfg.user;
                home.homeDirectory = cfg.homeDir;
                home.stateVersion = "25.11";
              }
            )
            ./modules/shared/home-manager.nix
          ];
        };
    in
    {
      homeConfigurations = inputs.nixpkgs.lib.mapAttrs mkHome hosts;

      darwinConfigurations = {
        darwin = inputs.darwin.lib.darwinSystem {
          system = hosts.darwin.system;
          specialArgs = {
            inherit paths;
            user = hosts.darwin.user;
            homeDir = hosts.darwin.homeDir;
            userIsAdmin = true;
            inherit inputs;
          };
          modules = [
            {
              nixpkgs = {
                overlays = overlays;
                config.allowUnfree = true;
              };
            }
            inputs.home-manager.darwinModules.home-manager
            inputs.nix-homebrew.darwinModules.nix-homebrew
            ./modules/darwin
          ];
        };
      };
    };
}
