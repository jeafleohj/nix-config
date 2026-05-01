{ inputs, lib }:

let
  hasPinned = builtins.hasAttr "nixpkgs-pinned" inputs;
in
# Keep overlay composition here so flake.nix only wires inputs and hosts.
[
  inputs.rust-overlay.overlays.default
  (import ./packages.nix { inherit inputs; })
]
++ lib.optionals hasPinned [
  (import ./pinned.nix { inherit inputs; })
]
