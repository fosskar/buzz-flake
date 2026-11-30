# buzz-flake

Nix packaging for [block/buzz](https://github.com/block/buzz) and
[block/buzz-app](https://github.com/block/buzz-app): the desktop app,
self-hosted relay and pairing servers, always-on community agents, and NixOS,
Home Manager, and Clan modules.

## Packages

| Attribute | Contents |
| --- | --- |
| `buzz-relay` *(default)* | `buzz-relay` with `git` on `PATH` and the web bundles preconfigured, plus `buzz-admin` and `buzz-pair-relay` |
| `buzz-web` | Static `web` and `admin-web` bundles served by the relay |
| `buzz-sidecars` | `buzz` CLI, `buzz-acp`, `buzz-agent`, `buzz-backend-kubernetes`, `buzz-dev-mcp`, and `git-credential-nostr` |
| `buzz-app` | Buzz desktop app from [block/buzz-app](https://github.com/block/buzz-app), bundling `goose-acp` and `buzz-agent-command` |

```console
nix run github:fosskar/buzz-flake#buzz-app
nix build github:fosskar/buzz-flake#buzz-relay
```

All packages (plus internal `buzz-source`, `buzz-app-source`, and
`buzz-app-goose-acp` attributes) are also exposed via `overlays.default`.

`buzz-app` includes Mesh-LLM so **Shared compute** can share local inference
with relay members. Its wrapper exposes the GCC and Vulkan libraries required by
Mesh-LLM's downloaded native runtime; GPU inference also requires
`hardware.graphics.enable = true`.

## Modules

| Output | Target | Purpose |
| --- | --- | --- |
| `nixosModules.buzz` | NixOS | Installs `buzz-app` (`programs.buzz`) |
| `nixosModules.buzz-server` *(default)* | NixOS | Runs `buzz-relay`, optional `buzz-pair-relay`, PostgreSQL, Redis, and declarative membership (`services.buzz-server`) |
| `homeModules.buzz-agents` | Home Manager | Runs always-on `buzz-acp` community agent user services (`services.buzz-agents`) |
| `clan.modules.buzz` | Clan | Multi-machine `server` and `client` roles with secret generation via Clan vars |

### Desktop app (`nixosModules.buzz`)

Installs `buzz-app` system-wide; `programs.buzz.package` overrides the package
(for example `buzz-app.override { defaultCommunityUrl = "wss://buzz.example.com"; }`).

```nix
programs.buzz.enable = true;
```

### Relay server (`nixosModules.buzz-server`)

```nix
{
  inputs.buzz-flake.url = "github:fosskar/buzz-flake";

  outputs = { nixpkgs, buzz-flake, ... }: {
    nixosConfigurations.relay = nixpkgs.lib.nixosSystem {
      modules = [
        buzz-flake.nixosModules.buzz-server
        {
          nixpkgs.hostPlatform = "x86_64-linux";

          services.buzz-server = {
            enable = true;
            relayUrl = "wss://buzz.example.com";
            s3.endpoint = "https://s3.example.com";
            environmentFile = "/run/secrets/buzz-relay.env";
            pairingRelay = {
              enable = true;
              bindAddress = "127.0.0.1:5000";
            };
            members = {
              "<operator-pubkey>" = "admin";
              "<headless-agent-pubkey>" = "member";
            };
          };
        }
      ];
    };
  };
}
```

By default, the module provisions a local PostgreSQL database
(`database.createLocally`), runs a dedicated Redis instance
(`redis.createLocally`), and applies embedded database migrations on startup
(`autoMigrate`).

#### External requirements

- **Object storage.** Media and durable git data live in S3; the relay probes
  the bucket at startup and exits if it is unreachable. Point `s3.endpoint` at
  MinIO, Garage, or a hosted S3-compatible bucket.
- **Secrets.** Supply an `environmentFile` containing at least:
  - `BUZZ_RELAY_PRIVATE_KEY` — 64 hex characters from `buzz-admin generate-key`
    (without it, the relay falls back to an insecure development key).
  - `BUZZ_GIT_HOOK_HMAC_SECRET` — at least 32 characters (regenerated on every
    start when unset).
  - `BUZZ_S3_ACCESS_KEY` and `BUZZ_S3_SECRET_KEY`.
- **TLS & reverse proxy.** The relay speaks plain HTTP/WebSocket on
  `bindAddress` (`127.0.0.1:3000` by default). Terminate TLS in a reverse proxy
  and match `relayUrl` to the public `wss://` URL used in NIP-42 authentication
  challenges.
- **Pairing route.** When `pairingRelay.enable = true`, proxy the advertised
  `pairingRelay.url` (`<relayUrl>/pair` by default) to
  `pairingRelay.bindAddress`. Pairing events are held in memory only.

`members` declaratively grants `member` or `admin` roles after relay startup via
`buzz-admin add-member`. Reconciliation is additive and idempotent: members
admitted via invite links or manual CLI calls are preserved.

Relay environment variables without a dedicated option can be passed through
`services.buzz-server.settings`:

```nix
services.buzz-server.settings = {
  BUZZ_REQUIRE_AUTH_TOKEN = true;
  RUST_LOG = "info";
};
```

### Community agents (`homeModules.buzz-agents`)

Runs always-on `buzz-acp` harnesses as systemd user services. Each harness
manages its relay connection, author gate, sessions, context, and Nostr profile,
and spawns `buzz-agent` (with `buzz-dev-mcp`) against OpenRouter.

```nix
{
  imports = [ inputs.buzz-flake.homeModules.buzz-agents ];

  services.buzz-agents = {
    enable = true;
    relayUrl = "wss://buzz.example.com";
    ownerPubkey = "<operator-pubkey>";
    openrouterEnvironmentFile = "/run/secrets/openrouter.env";
    agents.assistant = {
      displayName = "Assistant";
      model = "deepseek/deepseek-v4-flash-0731";
      systemPrompt = "Helpful community agent.";
      privateKeyFile = "/run/secrets/assistant.env";
      respondTo = "anyone";
    };
  };
}
```

`openrouterEnvironmentFile` supplies `OPENROUTER_API_KEY`; each agent's
`privateKeyFile` supplies `BUZZ_PRIVATE_KEY`. `respondTo` accepts `owner-only`
(default), `allowlist` (paired with `allowedUsers`), `anyone` (every identity
admitted by the relay), or `nobody`.

### Clan service (`clan.modules.buzz`)

Composes the NixOS server and desktop modules into `server` and `client` roles,
using Clan vars to prompt for S3 credentials and generate stable relay and
git-hook secrets.

```nix
inputs.buzz-flake.url = "github:fosskar/buzz-flake";

inventory.instances.buzz = {
  module = {
    name = "buzz";
    input = "buzz-flake";
  };
  roles.server.machines.relay.settings = {
    relayUrl = "wss://buzz.example.com";
    s3.endpoint = "https://s3.example.com";
    pairingRelay.enable = true;
    members."<operator-pubkey>" = "admin";
  };
  roles.client.tags = [ "workstation" ];
};
```

Run `clan vars generate relay` to enter the S3 credentials. See
[`modules/buzz-clan.md`](modules/buzz-clan.md) for the full list of role
settings.

## Development & updating

```console
nix fmt          # treefmt: nixfmt, deadnix, statix, mdformat
nix flake check  # formatting + NixOS smoke build
```

Two scripts advance the upstream pins and refresh their dependency hashes:

- `./packages/buzz-relay/update.sh` bumps `packages/buzz-relay/source.nix`
  (`buzz-relay`, `buzz-web`, `buzz-sidecars`) to the newest `desktop-v*` release
  in `block/buzz`.
- `./packages/buzz-app/update.sh` bumps `packages/buzz-app/source.nix`
  (`buzz-app` and its bundled `goose-acp` pin) to the newest stable
  `desktop-vX.Y.Z` tag in `block/buzz-app`.

Scheduled `nixbot` effects (`effects.nix`) run flake input updates and both
package updaters automatically.
