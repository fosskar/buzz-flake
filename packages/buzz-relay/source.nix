{ lib, fetchFromGitHub }:

# Single pinned block/buzz checkout shared by every package except buzz-app.
# Tracks `main` in block/buzz (desktop-v* tags ended at 0.5.30 when the desktop
# app split out to block/buzz-app).
rec {
  version = "0-unstable-2026-12-18";

  rev = "b254f6a16518c59bbd3a2059b39ad51842b81097";

  src = fetchFromGitHub {
    owner = "block";
    repo = "buzz";
    inherit rev;
    hash = "sha256-pTxYXmjXMs8IIZTlm3zdbA/MhYWWEXL2DEacuO70XNE=";
  };

  # Root workspace Cargo.lock, vendored with fetchCargoVendor. importCargoLock
  # cannot handle this lock: it carries sqlx-core 0.9.0 twice (crates.io and
  # the launchbadge/sqlx fork pinned via [patch.crates-io]) and names vendor
  # directories by name-version only.
  cargoHash = "sha256-BIX1o44/Evyejnu40ao2KUEG1CfA6/XoSI3imHuTc34=";

  # pnpm store hash for the web workspace. It follows the pin, so it lives here
  # rather than in buzz-web, where the updater would not be allowed to rewrite it.
  webPnpmHash = "sha256-SQHEbytWcwxWt8lfBipj98T6wIJWyTopRgxFjmpG1gM=";

  meta = {
    homepage = "https://github.com/block/buzz";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
  };
}
