{ lib, fetchFromGitHub }:

# Pinned block/buzz-app checkout plus the goose revision it bundles as
# goose-acp. `version` is the newest `desktop-vX.Y.Z` tag; update.sh skips
# betas and the `v*-preview.N.M` prereleases cut from main.
rec {
  version = "1.0.12";

  rev = "142816e6e13647060f54836903824d2a7d9f8d1d";

  src = fetchFromGitHub {
    owner = "block";
    repo = "buzz-app";
    inherit rev;
    hash = "sha256-mpMZr1uOZNnEkSRfV2FgP+AkV+lKzTTkGq7J1v9oSNg=";
  };

  cargoHash = "sha256-OSCcIveHTvb+dsvYwZ58U97ZRBA530IPz44I85jp24E=";
  pnpmHash = "sha256-7ss2uBDUhgYtNxKpjfnDQdtlJOPDLTmmbJOLd/3uV3I=";

  # runtime/goose-acp.json in the pinned checkout
  goose = {
    rev = "043d1be6acfcf17c7efae8a5613497728b71de88";
    hash = "sha256-ydxggOyQIaIIF0mVaOenNl9xrznp/Jrbm87WpfVn4Mc=";
    cargoHash = "sha256-Nqz9ZT/6HBbokvwSSOgSoP/tfRgMfXskEPhhwEoPrkg=";
  };

  meta = {
    homepage = "https://github.com/block/buzz-app";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
  };
}
