{
  user,
  homeDir,
  paths,
  versions,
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
          stateVersion = versions.homeState;
        };

        launchd.agents = {
        };
      };
  };
}
