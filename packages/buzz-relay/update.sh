#!/usr/bin/env nix
#!nix shell nixpkgs#bash nixpkgs#curl nixpkgs#gnused nixpkgs#gnugrep nixpkgs#nix nixpkgs#jq -c bash
# shellcheck shell=bash
#
# Moves the shared upstream pin to the latest commit on block/buzz `main` and
# refreshes the hashes that follow from it. Every package in this flake except
# buzz-app is cut from that one commit; buzz-app has its own update.sh.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." &>/dev/null && pwd)"
source_nix="$SCRIPT_DIR/source.nix"

gh_token="${RENOVATE_GITHUB_COM_TOKEN:-${GITHUB_TOKEN:-}}"
api() { curl --fail -sS ${gh_token:+-u ":$gh_token"} "https://api.github.com/repos/block/buzz/$1"; }

commit="$(api "commits/main")"
rev="$(jq -r '.sha // empty' <<<"$commit")"
date="$(jq -r '.commit.committer.date // empty' <<<"$commit" | cut -c1-10)"
if [[ -z $rev || -z $date ]]; then
  echo "could not determine latest commit on block/buzz main" >&2
  exit 1
fi

latest="0-unstable-$date"
current="$(sed -n 's/^[[:space:]]*version = "\([^"]*\)";.*/\1/p' "$source_nix" | head -1)"
current_rev="$(sed -n 's/^[[:space:]]*rev = "\([^"]*\)";.*/\1/p' "$source_nix" | head -1)"
if [[ $current_rev == "$rev" ]]; then
  echo ":: buzz already at $current (${rev:0:7})"
  exit 0
fi

src_hash="$(nix store prefetch-file --json --unpack --name source \
  "https://github.com/block/buzz/archive/$rev.tar.gz" | jq -r '.hash')"

sed -i \
  -e "s|^\([[:space:]]*\)version = \".*\";|\1version = \"$latest\";|" \
  -e "s|^\([[:space:]]*\)rev = \".*\";|\1rev = \"$rev\";|" \
  -e "s|^\([[:space:]]*\)hash = \".*\";|\1hash = \"$src_hash\";|" \
  "$source_nix"

# Fixed-output rebuild: plant a wrong hash, read the real one off the failure.
# All dependency hashes live in source.nix, the one file this updater owns.
set_hash() {
  sed -i "s|^\([[:space:]]*\)$1 = \".*\";|\1$1 = \"$2\";|" "$source_nix"
}

refresh_hash() {
  local name="$1" deps="$2" old log
  old="$(sed -n "s/^[[:space:]]*$name = \"\(.*\)\";.*/\1/p" "$source_nix")"
  set_hash "$name" "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="
  log="$(nix build "$REPO_ROOT#$deps" --no-link 2>&1 || true)"
  if ! grep -q "got:" <<<"$log"; then
    set_hash "$name" "$old"
    echo "$deps: failed to fetch" >&2
    exit 1
  fi
  set_hash "$name" "$(grep -oP 'got:\s+\K\S+' <<<"$log" | tail -1)"
}

refresh_hash cargoHash buzz-relay.cargoDeps
refresh_hash webPnpmHash buzz-web.pnpmDeps

echo ":: buzz $current -> $latest"
