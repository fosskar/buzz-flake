{ lib, fetchFromGitHub }:

# Pinned block/buzz-app checkout plus the goose revision it bundles as
# goose-acp. `version` is the newest `desktop-vX.Y.Z` tag; update.sh skips
# betas and the `v*-preview.N.M` prereleases cut from main.
rec {
  version = "1.0.15";

  rev = "91f13c56ae2d9642b4b823d6ad6e04a3eb4fa4f1";

  src = fetchFromGitHub {
    owner = "block";
    repo = "buzz-app";
    inherit rev;
    hash = "sha256-upUIHBNfEyXEoRbotvN3OGlgOgE4bkmVioqr9BDY64Q=";
  };

  cargoHash = "sha256-m344dV952VByHgUl01OWZ3olnozjs9hnzgLwzzy7Blw=";
  pnpmHash = "sha256-qcu9pOHEcJvPqVKzh92wJVcN11qdcIEh6WLMEwtUHXA=";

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
