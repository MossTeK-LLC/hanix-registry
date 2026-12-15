{ pkgs, registry, ... }:

{
  name = "hanix-registry-postgresql";
  nodes.machine = { ... }: {
    imports = [ registry.nixosModules.postgresql ];
    environment.systemPackages = [ pkgs.postgresql ];
    systemd.tmpfiles.rules = [ "d /var/lib/postgresql 0700 postgres postgres -" ];
    services.hanixRegistryPostgresql = {
      enable = true;
      dataPath = "/var/lib/postgresql";
      database = "example_app";
      user = "example_app";
    };
  };
  testScript = ''
    machine.wait_for_unit("hanix-registry-postgresql.service", timeout=60)
    machine.succeed("runuser -u postgres -- psql -d example_app -c \"create table sample (value text); insert into sample values ('ready');\"")
    machine.succeed("runuser -u postgres -- pg_dump example_app > /tmp/example.sql")
    machine.succeed("runuser -u postgres -- dropdb example_app && runuser -u postgres -- createdb -O example_app example_app")
    machine.succeed("runuser -u postgres -- psql example_app < /tmp/example.sql")
    machine.succeed("runuser -u postgres -- psql -tAc \"select value from sample\" example_app | grep -qx ready")
    machine.succeed("ss -ltn | grep -q '127.0.0.1:5432'")
  '';
}
