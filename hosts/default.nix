{ lib }:

let
  hostDirs = lib.filterAttrs (
    name: type: type == "directory" && builtins.pathExists (./. + "/${name}/default.nix")
  ) (builtins.readDir ./.);
in
lib.mapAttrs (name: _: import (./. + "/${name}")) hostDirs
