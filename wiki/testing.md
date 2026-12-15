# Registry testing

Run the complete registry gate from this repository:

```sh
nix flake check --accept-flake-config
```

Checks cover registry evaluation, the reference app, NFS provider mounting and
writes, PostgreSQL provisioning and backup/restore, and Caddy ingress routing.
The fleet repository separately verifies a pinned registry input with an
eligible reference-app node.

Passing local checks do not prove physical VIP failover, Authentik integration,
production credentials or a remote release until those are tested in the target
environment.
