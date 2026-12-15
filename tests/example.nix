{ pkgs, ... }:

{
  name = "hanix-reference-app";
  nodes.machine = { ... }: {
    imports = [ ../modules/example.nix ];
    environment.systemPackages = [ pkgs.curl ];
    services.hanixExample.enable = true;
  };
  testScript = ''
    machine.succeed("! systemctl is-active hanix-example.service")
    machine.succeed("systemctl start hanix-example.service")
    machine.wait_for_unit("hanix-example.service")
    machine.wait_for_open_port(8080)
    machine.succeed("curl --fail http://127.0.0.1:8080/")
    machine.succeed("systemctl stop hanix-example.service")
    machine.succeed("! systemctl is-active hanix-example.service")
  '';
}
