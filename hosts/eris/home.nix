{ pkgs, ... }:

{
  home.packages = [
    pkgs.pgadmin4-desktopmode
    pkgs.osv-scanner
    (import ./packages/mongodb-compass.nix { inherit pkgs; })
  ];
}
