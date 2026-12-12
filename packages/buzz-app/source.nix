{ lib, fetchFromGitHub }:

# Pinned block/buzz-app checkout plus the goose revision it bundles as
# goose-acp. `version` is the newest `desktop-vX.Y.Z` tag; update.sh skips
# betas and the `v*-preview.N.M` prereleases cut from main.
rec {
  version = "1.0.17";

  rev = "f8ef7bd673d0dc902bbd7284badffbcce2d8ff94";

  src = fetchFromGitHub {
    owner = "block";
    repo = "buzz-app";
    inherit rev;
    hash = "sha256-Qr4DzbpIly2Gs+9gNKOY+PIitPrc8sr9gscsM6H28bw=";
  };

  cargoHash = "sha256-tnvtbPihWRsm7LvVbdPV4CthrW0ZWVlI74poaHhiowc=";
  pnpmHash = "sha256-BFM0yxQ1M/ljex2ucjoF0ZKLjFyEGLYmDXB57EOFhvM=";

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
