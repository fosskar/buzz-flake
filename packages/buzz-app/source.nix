{ lib, fetchFromGitHub }:

# Pinned block/buzz-app checkout plus the goose revision it bundles as
# goose-acp. `version` is the newest `desktop-vX.Y.Z` tag; update.sh skips
# betas and the `v*-preview.N.M` prereleases cut from main.
rec {
  version = "1.0.21";

  rev = "f5188de0b85e9fe0e57009a77a1c135d632b8738";

  src = fetchFromGitHub {
    owner = "block";
    repo = "buzz-app";
    inherit rev;
    hash = "sha256-jnyUv5O/Gyiqz57dxY0KHBjrUmlz0y1bu8vQ7plWoL0=";
  };

  cargoHash = "sha256-vGx3bQT/biJ6pj0+6Sme2BMKvEoseqJk4gGPEUd1QWA=";
  pnpmHash = "sha256-TlOBtkrfPpzZE30Tl8z6CUKK64iStGxUs5YIClAKpYU=";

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
