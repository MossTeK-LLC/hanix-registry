# HaNix application registry wiki

The registry is the compatibility boundary between independently versioned
applications and fleet configuration. It is a pinned flake, not runtime state,
a secret store or a scheduler.

- [Application authoring](app-authoring.md)
- [Registry contract](registry-contract.md)
- [Testing](testing.md)

The registry exports `hanixContract`, `hanixApps` metadata and native
`nixosModules`. A consuming fleet pins a revision; managed nodes do not keep a
registry checkout.
