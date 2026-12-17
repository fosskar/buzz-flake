{ lib, fetchFromGitHub }:

# Pinned block/buzz-app checkout plus the goose revision it bundles as
# goose-acp. `version` is the newest `desktop-vX.Y.Z` tag; update.sh skips
# betas and the `v*-preview.N.M` prereleases cut from main.
rec {
  version = "1.0.20";

  rev = "f11416b2df17d17e344f5d164e03099999c7a3df";

  src = fetchFromGitHub {
    owner = "block";
    repo = "buzz-app";
    inherit rev;
    hash = "sha256-x/V+TnukMnHC8d2MYXihlQPcBKa/33SzfpgaSSeD5G4=";
  };

  cargoHash = "sha256-1g1Qyj/7iVJeoDOSYuuTtbuUdSxIhaEOeP+7GUWgIBs=";
  pnpmHash = "sha256-masUWe477XlWqLUSVtv4K/WQjLuETCHvVgWR7jWpz8o=";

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
