{ lib, fetchFromGitHub }:

# Pinned block/buzz-app checkout plus the goose revision it bundles as
# goose-acp. `version` is the newest `desktop-vX.Y.Z` tag; update.sh skips
# betas and the `v*-preview.N.M` prereleases cut from main.
rec {
  version = "1.0.24";

  rev = "b91b20382498d52aaf8ae8ee26cd80b732f1fddf";

  src = fetchFromGitHub {
    owner = "block";
    repo = "buzz-app";
    inherit rev;
    hash = "sha256-0QJoC7p5Jzw/cpCQzqFS/PfXVAd3Fjbk9yl7RC0q5kU=";
  };

  cargoHash = "sha256-SO5HILgKHJhx5w7LySu/cfc/c8SsQ3/2U/EvJoSZ/TQ=";
  pnpmHash = "sha256-r0A7exS/lldc4RvryO+Bd+K1RlBwIi0/Slb/LKsSA9I=";

  # runtime/goose-acp.json in the pinned checkout
  goose = {
    rev = "360f14ee4502bc815f57a632632dd516c983e816";
    hash = "sha256-RtiWnPWGbE/TXfwsmwBxwtDZ/yjjxCfcGXimizB14gQ=";
    cargoHash = "sha256-K/YHkectbQyEDfo+GszVf3YvUN+v13nSKTR2PD5aOo8=";
  };

  meta = {
    homepage = "https://github.com/block/buzz-app";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
  };
}
