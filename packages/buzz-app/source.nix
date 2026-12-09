{ lib, fetchFromGitHub }:

# Pinned block/buzz-app checkout plus the goose revision it bundles as
# goose-acp. `version` is the newest `desktop-vX.Y.Z` tag; update.sh skips
# betas and the `v*-preview.N.M` prereleases cut from main.
rec {
  version = "1.0.14";

  rev = "d802d31bc1347fe4ebedd8b5a92f48c565e9fe83";

  src = fetchFromGitHub {
    owner = "block";
    repo = "buzz-app";
    inherit rev;
    hash = "sha256-niSxeR7LbauNk9OgxxIV4jfzuVbC5kCh6IGZj5fN0ss=";
  };

  cargoHash = "sha256-zJbY9xWiHE/q0sHPq8nyMok2rq3DncB+SvqL1PZ0nnY=";
  pnpmHash = "sha256-66PB+fYiKdlBsbOE/ID9ZbmlSmgF2/g0gumBfcEace4=";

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
