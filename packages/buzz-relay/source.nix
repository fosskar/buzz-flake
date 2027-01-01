{ lib, fetchFromGitHub }:

# Single pinned block/buzz checkout shared by every package except buzz-app.
# Tracks `main` in block/buzz (desktop-v* tags ended at 0.5.30 when the desktop
# app split out to block/buzz-app).
rec {
  version = "0-unstable-2026-12-31";

  rev = "ba5a0716b45ad90a04084ee4ad81220a0e016267";

  src = fetchFromGitHub {
    owner = "block";
    repo = "buzz";
    inherit rev;
    hash = "sha256-xz5Y1nDF8OfNQnNpE3tFWBOo++w2CX76CGS8n2PzK3Y=";
  };

  # Root workspace Cargo.lock, vendored with fetchCargoVendor. importCargoLock
  # cannot handle this lock: it carries sqlx-core 0.9.0 twice (crates.io and
  # the launchbadge/sqlx fork pinned via [patch.crates-io]) and names vendor
  # directories by name-version only.
  cargoHash = "sha256-ddJzBra0P+F7Ef65yeXADVZrqe+TkUL4Y1z1ShJlLAY=";

  # pnpm store hash for the web workspace. It follows the pin, so it lives here
  # rather than in buzz-web, where the updater would not be allowed to rewrite it.
  webPnpmHash = "sha256-SQHEbytWcwxWt8lfBipj98T6wIJWyTopRgxFjmpG1gM=";

  meta = {
    homepage = "https://github.com/block/buzz";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
  };
}
