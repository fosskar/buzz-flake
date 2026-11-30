{
  lib,
  rustPlatform,
  aws-lc,
  buzz-source,
  buzz-web,
  pkg-config,
  git,
  makeWrapper,
}:

rustPlatform.buildRustPackage (_finalAttrs: {
  pname = "buzz-relay";
  inherit (buzz-source) version src cargoHash;

  patches = [ ./retry-postgres-startup.patch ];

  nativeBuildInputs = [
    pkg-config
    makeWrapper
  ];

  buildInputs = [ aws-lc ];

  cargoBuildFlags = [
    "--package=buzz-relay"
    "--package=buzz-admin"
    "--package=buzz-pair-relay"
  ];

  # The workspace test suite needs a live Postgres, Redis and S3.
  doCheck = false;

  postInstall = ''
    wrapProgram $out/bin/buzz-relay \
      --prefix PATH : ${lib.makeBinPath [ git ]} \
      --set-default BUZZ_WEB_DIR ${buzz-web}/web \
      --set-default BUZZ_ADMIN_WEB_DIR ${buzz-web}/admin-web
  '';

  passthru = { inherit buzz-web; };

  meta = buzz-source.meta // {
    description = "Buzz relay server, admin CLI and pair relay";
    mainProgram = "buzz-relay";
  };
})
