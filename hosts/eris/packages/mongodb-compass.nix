{ pkgs }:

# Keep the 1.44.4 Compass client for legacy MongoDB servers, while reusing
# the current nixpkgs package recipe and its current glibc/graphics libraries.
pkgs.mongodb-compass.overrideAttrs (_: rec {
  version = "1.44.4";
  src = pkgs.fetchurl {
    url = "https://downloads.mongodb.com/compass/mongodb-compass_${version}_amd64.deb";
    hash = "sha256-0b0bdKRw+l4m144OVaH/KHB+UtAZ0zIA7KlP9zOE7A8=";
  };
})
