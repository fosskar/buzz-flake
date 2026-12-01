{ lib, fetchFromGitHub }:

# Pinned block/buzz-app checkout plus the goose revision it bundles as
# goose-acp. `version` is the newest `desktop-vX.Y.Z` tag; update.sh skips
# betas and the `v*-preview.N.M` prereleases cut from main.
rec {
  version = "1.0.9";

  rev = "464b1b4fb6b32de5c25921a8278a2d13b14f4c4e";

  src = fetchFromGitHub {
    owner = "block";
    repo = "buzz-app";
    inherit rev;
    hash = "sha256-acfVAi45HfWWHYD2GpUeIvnQqOF0dXEcDEhEWAdqA8g=";
  };

  cargoHash = "sha256-OSCcIveHTvb+dsvYwZ58U97ZRBA530IPz44I85jp24E=";
  pnpmHash = "sha256-7ss2uBDUhgYtNxKpjfnDQdtlJOPDLTmmbJOLd/3uV3I=";

  # runtime/goose-acp.json in the pinned checkout
  goose = {
    rev = "fb55b5a6d7f5b5df96c8f817f1cde6a81880d9f1";
    hash = "sha256-gXk9tnTp9vfL1/9BEJ7TYBZdemAnoc039pMzabRqxhU=";
    cargoHash = "sha256-vqKRl4qxlHDEqe652BPtfnWvsee/X0rwaFcuY9AoA7Q=";
  };

  meta = {
    homepage = "https://github.com/block/buzz-app";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
  };
}
