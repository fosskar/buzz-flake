# buzz-flake

Nix packaging and modules for `block/buzz` and `block/buzz-app`: desktop app, self-hosted relay and pairing servers, community agents, and NixOS/Home Manager/Clan modules.

## rules

- keep flake inputs minimal (`nixpkgs` and `nixbot` only; no `flake-parts` or `treefmt-nix`)
- expose all packages (including internal `buzz-source`, `buzz-app-source`, and `buzz-app-goose-acp`) through `overlays.default`
- keep `modules/buzz-clan.md` in sync whenever `clan.modules.buzz` role settings change

## architecture

Source routing:

- overlay & packages: `packages/overlay.nix`, `packages/{buzz-relay,buzz-web,buzz-sidecars,buzz-app}/`
- NixOS modules: `modules/buzz.nix` (`programs.buzz`), `modules/buzz-server.nix` (`services.buzz-server`)
- Home Manager module: `modules/buzz-agents.nix` (`services.buzz-agents`)
- Clan service: `modules/buzz-clan.nix`, `modules/buzz-clan.md`
- smoke checks & CI effects: `checks/nixos-module.nix`, `effects.nix`, `treefmt.nix`

## verification

```bash
nix fmt
nix build --no-link -L .#checks.x86_64-linux.{formatting,nixos-module}
nix build --no-link -L .#packages.x86_64-linux.{buzz-relay,buzz-app,buzz-sidecars,buzz-web}
```

- skip `nix flake check` on `x86_64-linux` hosts with `aarch64-linux` `binfmt` enabled (multi-arch `checks`)

## updating

- `./packages/buzz-relay/update.sh` bumps `packages/buzz-relay/source.nix` (`buzz-relay`, `buzz-web`, `buzz-sidecars`)
- `./packages/buzz-app/update.sh` bumps `packages/buzz-app/source.nix` (`buzz-app` and bundled `goose-acp`)
- `effects.nix` runs scheduled `nixbot` effects for flake inputs and both package updaters

## sharp edges

- `buzz-app` bundles `goose-acp` and `buzz-agent-command`, and its wrapper exposes GCC and Vulkan libraries needed by Mesh-LLM's downloaded runtime
- `services.buzz-server` binds plain HTTP/WebSocket on `127.0.0.1:3000` by default and exits at startup if its S3 bucket is unreachable
