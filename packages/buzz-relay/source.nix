{ lib, fetchFromGitHub }:

# Single pinned block/buzz checkout shared by every package except buzz-app.
# Tracks `main` in block/buzz (desktop-v* tags ended at 0.5.30 when the desktop
# app split out to block/buzz-app).
rec {
  version = "0-unstable-2026-12-29";

  rev = "27206ccbdb66e1efa42f4206d1c62982a7fa06cc";

  src = fetchFromGitHub {
    owner = "block";
    repo = "buzz";
    inherit rev;
    hash = "sha256-j679Rw2I1guM8jbahrgflRUXKcLVyxiZZnkrZ4GBYb0=";
  };

  # Root workspace Cargo.lock, vendored with fetchCargoVendor. importCargoLock
  # cannot handle this lock: it carries sqlx-core 0.9.0 twice (crates.io and
  # the launchbadge/sqlx fork pinned via [patch.crates-io]) and names vendor
  # directories by name-version only.
  cargoHash = "sha256-fv0CLpoeMPHF4fV8B+/273tkBKrb34h49IT4RkiKJ5U=";

  # pnpm store hash for the web workspace. It follows the pin, so it lives here
  # rather than in buzz-web, where the updater would not be allowed to rewrite it.
  webPnpmHash = "sha256-SQHEbytWcwxWt8lfBipj98T6wIJWyTopRgxFjmpG1gM=";

  meta = {
    homepage = "https://github.com/block/buzz";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
  };
}
