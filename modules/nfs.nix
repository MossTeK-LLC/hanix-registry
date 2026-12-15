{ config, lib, pkgs, ... }:

let
  settings = config.services.hanixRegistryNfs;
  clients = lib.concatMapStringsSep " " (client:
    "${client}(rw,sync,root_squash,no_subtree_check,fsid=0)") settings.authorizedClients;
in
{
  options.services.hanixRegistryNfs = {
    enable = lib.mkEnableOption "the registry NFS provider";
    exportPath = lib.mkOption { type = lib.types.str; };
    authorizedClients = lib.mkOption { type = lib.types.listOf lib.types.str; default = [ ]; };
    providerNode = lib.mkOption { type = lib.types.str; };
  };
  config = lib.mkIf settings.enable {
    assertions = [
      { assertion = lib.hasPrefix "/" settings.exportPath; message = "registry NFS export must be absolute"; }
      { assertion = settings.authorizedClients != [ ]; message = "registry NFS clients are required"; }
    ];
    services.nfs.server.enable = true;
    services.nfs.server.exports = "${settings.exportPath} ${clients}";
    systemd.services.hanix-registry-nfs-provider = {
      description = "Registry NFS provider readiness";
      wantedBy = [ "multi-user.target" ];
      after = [ "nfs-server.service" "local-fs.target" ];
      requires = [ "nfs-server.service" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${pkgs.coreutils}/bin/test -d ${settings.exportPath}";
      };
    };
  };
}
