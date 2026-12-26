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

      hosts = import ./hosts { inherit lib; };
      darwinHosts = lib.filterAttrs (_: cfg: lib.hasSuffix "-darwin" cfg.system) hosts;

      hostArgs = cfg: {
        inherit (cfg) user homeDir usePersonalSecrets;
        inherit inputs paths versions;
      };

      homeModules = name: cfg: [
        {
          xdg.configFile."nix-config/host".text = name;
          home.username = cfg.user;
          home.homeDirectory = cfg.homeDir;
          home.stateVersion = versions.homeState;
        }
        ./modules/shared/home-manager.nix
      ] ++ (cfg.homeModules or [ ]);

      mkHome =
        name: cfg:
        inputs.home-manager.lib.homeManagerConfiguration {
          pkgs = mkPkgs cfg.system;
          extraSpecialArgs = hostArgs cfg;
          modules = homeModules name cfg;
        };

      mkDarwin =
        name: cfg:
        inputs.darwin.lib.darwinSystem {
          inherit (cfg) system;
          specialArgs = hostArgs cfg // {
            userIsAdmin = cfg.userIsAdmin or false;
            homeManagerModules = homeModules name cfg;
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
          ] ++ (cfg.darwinModules or [ ]);
        };
    in
    {
      ci.matrix = import ./.github/ci-matrix.nix hosts;
      homeConfigurations = lib.mapAttrs mkHome hosts;
      darwinConfigurations = lib.mapAttrs mkDarwin darwinHosts;
    };
}
