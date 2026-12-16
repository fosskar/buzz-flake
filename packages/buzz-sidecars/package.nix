{
  rustPlatform,
  aws-lc,
  buzz-source,
  pkg-config,
}:

# CLI and git helper binaries from the block/buzz workspace.
rustPlatform.buildRustPackage (_finalAttrs: {
  pname = "buzz-sidecars";
  inherit (buzz-source) version src cargoHash;

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ aws-lc ];

  cargoBuildFlags = [
    "--package=buzz-cli"
    "--package=git-credential-nostr"
    "--package=git-sign-nostr"
  ];

  doCheck = false;

  meta = buzz-source.meta // {
    description = "Buzz CLI and Nostr git helper binaries";
    mainProgram = "buzz";
  };
})
