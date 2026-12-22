{ pkgs, ... }:

{
  home.packages = [
    pkgs.pgadmin4-desktopmode
    pkgs.osv-scanner
  ];
}
