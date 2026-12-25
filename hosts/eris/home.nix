{ pkgs, ... }:

{
  home.packages = [
    pkgs.pgadmin4-desktopmode
    (import ./packages/mongodb-compass.nix { inherit pkgs; })
  ];
}
