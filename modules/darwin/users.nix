{
  config,
  pkgs,
  lib,
  user,
  homeDir,
  userIsAdmin,
  ...
}:
{
  users.users.${user} = {
    name = user;
    home = homeDir;
    shell = pkgs.zsh;
    isHidden = false;
  };

  system.primaryUser = user;
  system.stateVersion = 6;

  # Keep $HOME consistent during root activation.
  environment.variables.HOME = homeDir;

  users.groups = lib.mkIf userIsAdmin {
    admin.members = [ user ];
    wheel.members = [ user ];
  };
}
