{
  description = "Pinned HaNix application registry fixtures";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
  inputs.portal.url = "github:MossTeK-LLC/hanix-portal/5fadd71";

  outputs = { self, nixpkgs, portal, ... }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      exampleApp = {
        schemaVersion = 1;
        appId = "example.app";
        title = "HaNix example service";
        description = "A minimal reference application for registry integration.";
        upstreamVersion = "1.0.0";
        flakeRevision = "fixture-1";
        instanceId = "example";
        contractVersion = 1;
        systems = systems;
        capabilities = { web = false; sso = false; storage = false; };
        module = ./modules/example.nix;
      };
    in {
      registryVersion = 1;
      hanixContract = {
        schemaVersion = 1;
        supportedSystems = systems;
      };
      nixosModules.default = ./modules/example.nix;
      nixosModules.nfsProvider = ./modules/nfs.nix;
      nixosModules.postgresql = ./modules/postgresql.nix;
      nixosModules.ingress = ./modules/ingress.nix;
      nixosModules.portal = { pkgs, ... }: {
        imports = [ portal.nixosModules.default ];
        services.hanixPortal.package = portal.packages.${pkgs.system}.default;
        services.hanixPortal.registryApps = builtins.toJSON [ {
          name = "HaNix Portal";
          description = "Authenticated live view of the HaNix cluster.";
          url = "https://hanix.mossmsp.com/health";
          mode = "embedded";
          source = "hanix-registry";
          icon = "network";
          monitor = true;
        } ];
      };
      hanixApps.example = exampleApp;
      hanixApps.nfsProvider = {
        schemaVersion = 1;
        appId = "hanix.nfs-provider";
        title = "HaNix NFS provider";
        description = "Native NFSv4 provider backed by an administrator-declared dataset.";
        upstreamVersion = "1.0.0";
        flakeRevision = "fixture-1";
        instanceId = "nfs-provider";
        contractVersion = 1;
        systems = systems;
        capabilities = { web = false; sso = false; storage = true; };
        module = ./modules/nfs.nix;
      };
      hanixApps.portal = {
        schemaVersion = 1;
        appId = "hanix.portal";
        title = "HaNix Portal";
        description = "Authenticated live view of the HaNix cluster.";
        upstreamVersion = "0.1.0";
        flakeRevision = "5bfeb37";
        instanceId = "hanix-portal";
        contractVersion = 1;
        systems = [ "x86_64-linux" ];
        capabilities = { web = true; sso = false; storage = false; vip = true; };
        module = portal.nixosModules.default;
        package = portal.packages.x86_64-linux.default;
        lifecycle = "systemd";
        units = [ "hanix-portal.service" ];
        mainUnit = "hanix-portal.service";
        port = 8080;
        healthPath = "/health";
        eligibleGroups = [ "slaves" ];
        resources = { cpuShares = 100; memoryBytes = 134217728; };
        storage = [ ];
        dependencies = [ ];
        readiness = "http";
      };
      checks = nixpkgs.lib.genAttrs systems (system:
        let pkgs = import nixpkgs { inherit system; };
        in {
          evaluates = pkgs.runCommand "hanix-example-app-evaluates" { } ''
            test "${toString (builtins.length systems)}" = 2
            test "${toString (builtins.length (builtins.attrNames self.hanixApps))}" = 3
            test "${toString exampleApp.contractVersion}" = 1
            test "${toString (nixpkgs.lib.length (nixpkgs.lib.unique exampleApp.systems))}" = 2
            test -n "${exampleApp.title}"
            test -n "${exampleApp.flakeRevision}"
            test -e ${./modules/example.nix}
            touch $out
          '';
          vm = pkgs.nixosTest (import ./tests/example.nix { inherit pkgs; });
          nfsVm = pkgs.nixosTest (import ./tests/nfs.nix { inherit pkgs; registry = self; });
          postgresqlVm = pkgs.nixosTest (import ./tests/postgresql.nix { inherit pkgs; registry = self; });
          ingressVm = pkgs.nixosTest (import ./tests/ingress.nix { inherit pkgs; registry = self; });
        });
    };
}
