{ pkgs, registry, ... }:

{
  name = "hanix-registry-nfs-provider";
  nodes = {
    server = { ... }: {
      imports = [ registry.nixosModules.nfsProvider ];
      networking.firewall.allowedTCPPorts = [ 2049 ];
      systemd.tmpfiles.rules = [ "d /srv/registry-data 0777 root root -" ];
      services.hanixRegistryNfs = {
        enable = true;
        exportPath = "/srv/registry-data";
        authorizedClients = [ "client" ];
        providerNode = "server";
      };
    };
    client = { ... }: {
      boot.supportedFilesystems = [ "nfs" ];
      environment.systemPackages = [ pkgs.nfs-utils ];
    };
  };
  testScript = ''
    start_all()
    server.wait_for_unit("hanix-registry-nfs-provider.service", timeout=60)
    client.succeed("mkdir -p /mnt/registry && timeout 20 mount -t nfs -o vers=4,proto=tcp server:/ /mnt/registry")
    client.succeed("echo registry-data > /mnt/registry/data && grep -qx registry-data /mnt/registry/data")
  '';
}
