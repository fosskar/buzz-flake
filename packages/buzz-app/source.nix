{ lib, fetchFromGitHub }:

# Pinned block/buzz-app checkout plus the goose revision it bundles as
# goose-acp. `version` is the newest `desktop-vX.Y.Z` tag; update.sh skips
# betas and the `v*-preview.N.M` prereleases cut from main.
rec {
  version = "1.0.22";

  rev = "3076796f4adab620be15e16cc26fdc59d057cb4c";

  src = fetchFromGitHub {
    owner = "block";
    repo = "buzz-app";
    inherit rev;
    hash = "sha256-XkTguPFqPs82lJXJdBJ42rAgU29rQyHoO9nz18jGbrk=";
  };

  cargoHash = "sha256-vGx3bQT/biJ6pj0+6Sme2BMKvEoseqJk4gGPEUd1QWA=";
  pnpmHash = "sha256-3KFvMFz9jQjVagx57AIaFxTh4+gfTYTYPYgeFskwdaM=";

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
