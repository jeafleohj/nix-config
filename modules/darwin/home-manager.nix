{
  homeManagerModules,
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
        versions
        ;
    };
    users.${user}.imports = homeManagerModules;
  };
}
