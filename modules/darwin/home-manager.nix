{
  config,
  pkgs,
  lib,
  user,
  homeDir,
  paths,
  inputs ? { },
  ...
}:
{
  home-manager = {
    useGlobalPkgs = true;
    backupFileExtension = "backup";
    extraSpecialArgs = {
      inherit
        user
        homeDir
        paths
        inputs
        ;
    };
    users.${user} =
      {
        config,
        pkgs,
        lib,
        ...
      }:
      {
        imports = [
          (import ../shared/home-manager.nix {
            inherit
              config
              pkgs
              lib
              user
              homeDir
              paths
              ;
          })
        ];
        home = {
          username = user;
          homeDirectory = homeDir;
          stateVersion = "25.11";
        };

        launchd.agents = {
          # open-alacritty = {
          #   enable = true;
          #   config = {
          #     ProgramArguments = [
          #       "/usr/bin/open"
          #       "-a"
          #       "${homeDir}/Applications/Home Manager Apps/Alacritty.app"
          #     ];
          #     RunAtLoad = true;
          #   };
          # };
          # open-chatgpt-atlas = {
          #   enable = true;
          #   config = {
          #     ProgramArguments = [
          #       "/usr/bin/open"
          #       "-a"
          #       "/Applications/ChatGPT Atlas.app"
          #     ];
          #     RunAtLoad = true;
          #   };
          # };
        };
      };
  };
}
