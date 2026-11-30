# Buzz Clan service

The `server` role runs one self-hosted Buzz relay using this flake's NixOS
module, provisioning local PostgreSQL and Redis instances by default. The
`client` role installs the `buzz-app` desktop client.

## Inventory

Add `buzz-flake` as a flake input, then declare an instance:

```nix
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

Run `clan vars generate relay` to enter the S3 access key and secret key. The
service generator writes those credentials into a deployed environment file
alongside generated `BUZZ_RELAY_PRIVATE_KEY` and `BUZZ_GIT_HOOK_HMAC_SECRET`
values. Regenerating the vars replaces both generated secrets.

Object storage is mandatory: the relay probes the configured bucket at startup
and exits if the probe fails. TLS and the public reverse proxy are managed
outside this service; `relayUrl` must match the public WebSocket URL clients
connect to.

## `server` settings

- `relayUrl`: public WebSocket URL used for NIP-42 challenges; required.
- `bindAddress`: API listen address. Defaults to `127.0.0.1:3000`.
- `pairingRelay.enable`: run the in-memory device-pairing relay sidecar.
  Defaults to `false`.
- `pairingRelay.bindAddress`: pairing WebSocket listen address. Defaults to
  `127.0.0.1:5000`.
- `pairingRelay.url`: public pairing WebSocket URL advertised in NIP-11.
  Defaults to `<relayUrl>/pair`.
- `adminHost`: bare authority serving the admin UI. Defaults to `null`
  (disabled).
- `openFirewall`: open the API port in the firewall. Defaults to `false`.
- `autoMigrate`: apply embedded PostgreSQL migrations at startup. Defaults to
  `true`.
- `database.createLocally`: provision local PostgreSQL. Defaults to `true`.
- `database.url`: PostgreSQL connection URL. Defaults to the local Unix socket.
- `redis.createLocally`: provision dedicated local Redis. Defaults to `true`.
- `redis.url`: Redis connection URL. Defaults to `redis://127.0.0.1:6380`.
- `s3.endpoint`: S3-compatible endpoint; required.
- `s3.bucket`: bucket name. Defaults to `buzz-media`.
- `s3.region`: region. Defaults to `us-east-1`.
- `s3.addressingStyle`: `path` or `virtual-host`. Defaults to `path`.
- `requireAuthToken`: require authentication tokens
  (`BUZZ_REQUIRE_AUTH_TOKEN`). Defaults to `false`.
- `requireRelayMembership`: require relay membership
  (`BUZZ_REQUIRE_RELAY_MEMBERSHIP`). Defaults to `false`.
- `members`: declarative map of pubkey to role (`member` or `admin`), reconciled
  additively after relay startup. Defaults to `{ }`.
- `settings`: extra relay environment variables merged into
  `services.buzz-server.settings`. Defaults to `{ }`.

## `client` role

Installs `buzz-app` via `programs.buzz`. Identity keys are not managed by Clan;
they are created inside the app and stored in the user's keyring.

`buzz-app` is installed without overriding `defaultCommunityUrl` so client
machines can fetch the prebuilt package from the binary cache. Join the relay
once in the app with **Join a community**.
