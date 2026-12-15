# Authoring a registry application

## Create metadata

Export a native NixOS module and metadata identifying the exact source:

```nix
hanixApps.example = {
  schemaVersion = 1;
  appId = "example.app";
  title = "Example service";
  description = "A disposable reference service.";
  upstreamVersion = "1.0.0";
  flakeRevision = "<immutable-source-revision>";
  instanceId = "example";
  contractVersion = 1;
  systems = [ "x86_64-linux" "aarch64-linux" ];
  capabilities = { web = true; sso = false; storage = false; };
  module = ./modules/example.nix;
};
```

Metadata is generated from Nix source; do not duplicate it in a manual
JSON/YAML/TOML catalog.

## Implement the module

Declare typed options, packages, systemd units, readiness and service-specific
settings. Bind privately. Do not put scheduler, etcd ownership or failover
logic in the app module, and do not embed credentials or fixed production
addresses.

```nix
services.hanix.apps.example = {
  enable = true;
  appType = "singleton";
  placement.groups = [ "workload" ];
  units = [ "example.service" ];
  mainUnit = "example.service";
  port = 8080;
  web.enable = true;
  web.domain = "example.example.org";
  readiness = "tcp";
};
```

## Test and pin

Use `pkgs.nixosTest` for evaluation, startup, readiness, private endpoint,
ineligible configuration, provider failure and persistent-data behavior.

```sh
nix flake check --accept-flake-config
nix build .#checks.x86_64-linux.exampleVm --accept-flake-config --no-link
```

Export the module and metadata, update the private fleet's locked registry
input, evaluate the affected configuration, and review the lock diff. A source
push is not a deployment until the consuming fleet fetches, builds, activates
and reports the intended revision.

## Review checklist

- stable ID and exact source revision;
- compatible contract/schema version and systems;
- lifecycle, placement and systemd unit graph;
- readiness and endpoint publication;
- storage/provider/dependency behavior;
- supported and unsupported SSO modes;
- no secrets, mutable sources, hardcoded hosts or custom supervisor;
- disposable tests and a recovery story for persistent data.
