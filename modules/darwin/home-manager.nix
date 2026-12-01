{
  user,
  homeDir,
  paths,
  usePersonalSecrets,
  versions,
  inputs,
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
        usePersonalSecrets
        inputs
        ;
    };
    users.${user} = {
      imports = [ ../shared/home-manager.nix ];
      home = {
        username = user;
        homeDirectory = homeDir;
        stateVersion = versions.homeState;
      };
    };
  };
}
