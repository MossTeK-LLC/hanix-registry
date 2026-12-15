{ config, lib, pkgs, ... }:

let
  settings = config.services.hanixRegistryPostgresql;
in
{
  options.services.hanixRegistryPostgresql = {
    enable = lib.mkEnableOption "the registry PostgreSQL provider";
    database = lib.mkOption { type = lib.types.str; default = "hanix_app"; };
    user = lib.mkOption { type = lib.types.str; default = "hanix_app"; };
    dataPath = lib.mkOption {
      type = lib.types.str;
      description = "Local ZFS-backed PostgreSQL data path; never a shared NFS path.";
    };
    port = lib.mkOption { type = lib.types.port; default = 5432; };
  };

  config = lib.mkIf settings.enable {
    assertions = [
      { assertion = lib.hasPrefix "/" settings.dataPath; message = "PostgreSQL data path must be absolute"; }
      { assertion = settings.user != "postgres"; message = "PostgreSQL app user must be separate from postgres"; }
    ];
    services.postgresql = {
      enable = true;
      ensureDatabases = [ settings.database ];
      ensureUsers = [ { name = settings.user; ensureDBOwnership = true; } ];
      dataDir = settings.dataPath;
      settings = {
        listen_addresses = lib.mkForce "127.0.0.1";
        port = lib.mkForce settings.port;
      };
    };
    systemd.services.hanix-registry-postgresql = {
      description = "Registry PostgreSQL provider readiness";
      wantedBy = [ "multi-user.target" ];
      after = [ "postgresql.service" ];
      requires = [ "postgresql.service" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${pkgs.postgresql}/bin/pg_isready -h 127.0.0.1 -p ${toString settings.port} -d ${settings.database}";
      };
    };
  };
}
