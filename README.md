# HaNix registry

This flake is the pinned application catalog boundary. Its `flake.lock` pins
the Nix inputs, `hanixContract` declares the compatible core schema, and
`hanixApps` exports versioned application metadata plus native NixOS modules.

The registry contains no credentials and no runtime scheduler state. Managed
fleets consume a pinned revision; they do not maintain a registry checkout.

Read the [registry wiki](wiki/README.md) for the application standard,
authoring workflow, contract and test guidance.

## SSO convention

Applications declare `sso` capabilities and endpoint declarations select
`none`, `oidc`, `saml`, or `proxy`; core validation rejects unsupported modes.
Proxy identity headers are trusted only from the configured ingress. Authentik
is optional, never required for SSH or the controller, and provider credentials
remain runtime-only.

## App authoring workflow

Add a package and native NixOS module, declare lifecycle, systemd units, ports,
readiness, placement, capabilities, storage and provider dependencies, then
add a disposable NixOS test. Run `nix flake check`, export the metadata and
module, and update the consuming fleet's pinned registry input. The scheduler
continues to own assignment and readiness; registry modules describe services.
