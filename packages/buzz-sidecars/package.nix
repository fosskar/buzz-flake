{
  rustPlatform,
  aws-lc,
  buzz-source,
  pkg-config,
}:

# CLI, ACP harness, agent, and MCP binaries from the block/buzz workspace.
rustPlatform.buildRustPackage (_finalAttrs: {
  pname = "buzz-sidecars";
  inherit (buzz-source) version src cargoHash;

  nativeBuildInputs = [ pkg-config ];

  buildInputs = [ aws-lc ];

  cargoBuildFlags = [
    "--package=buzz-acp"
    "--package=buzz-agent"
    "--package=buzz-backend-kubernetes"
    "--package=buzz-dev-mcp"
    "--package=git-credential-nostr"
    "--package=buzz-cli"
  ];

  doCheck = false;

  meta = buzz-source.meta // {
    description = "Buzz CLI, ACP agent harness, and helper binaries";
    mainProgram = "buzz";
  };
})
