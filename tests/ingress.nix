{ pkgs, registry }:

{
  name = "hanix-registry-ingress";
  nodes = {
    backend = { ... }: {
      networking.firewall.allowedTCPPorts = [ 80 ];
      services.httpd.enable = true;
      services.httpd.adminAddr = "127.0.0.1";
      services.httpd.virtualHosts."app.test" = {
        documentRoot = pkgs.writeTextDir "index.html" "reference-route-v1";
      };
    };
    ingress = { ... }: {
      imports = [ registry.nixosModules.ingress ];
      services.hanixRegistryIngress = {
        enable = true;
        routes."http://app.test".upstream = "http://backend:80";
      };
    };
  };
  testScript = ''
    start_all()
    backend.wait_for_unit("httpd.service")
    ingress.wait_for_unit("caddy.service")
    ingress.wait_for_open_port(80)
    ingress.succeed("curl --fail --silent -H 'Host: app.test' http://127.0.0.1/ | grep -F reference-route-v1")
  '';
}
