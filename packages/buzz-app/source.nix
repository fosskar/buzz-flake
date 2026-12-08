{ lib, fetchFromGitHub }:

# Pinned block/buzz-app checkout plus the goose revision it bundles as
# goose-acp. `version` is the newest `desktop-vX.Y.Z` tag; update.sh skips
# betas and the `v*-preview.N.M` prereleases cut from main.
rec {
  version = "1.0.13";

  rev = "e6d38cb78b71efd69a4a1a1b36f0aa843b1a9377";

  src = fetchFromGitHub {
    owner = "block";
    repo = "buzz-app";
    inherit rev;
    hash = "sha256-I/q26Fl55qPBJYDjUtv994qEPPyBwuCQzW1h6UUzVyA=";
  };

  cargoHash = "sha256-MyAo5cvCL3Pj9UjxZshhZQ6yJ1r1SxH58O4X68J/emA=";
  pnpmHash = "sha256-Hd4ltOcYg3umJZEHp/Cbix/1oxIIa0CQjlnhCzp6IgM=";

  # runtime/goose-acp.json in the pinned checkout
  goose = {
    rev = "12226d47d49606fae384e3e212c68f08ef862454";
    hash = "sha256-of4C5l3j94lv4WUS5tXt2wT+Tqr/aVJN9+o/ImI4z/M=";
    cargoHash = "sha256-9mFVplIz6tWhDupRfULdPZrkC3i41HwMxLYTdrc36C4=";
  };

  meta = {
    homepage = "https://github.com/block/buzz-app";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
  };
}
