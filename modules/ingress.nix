{ config, lib, ... }:

let
  settings = config.services.hanixRegistryIngress;
  routeConfig = lib.mapAttrs (_domain: route: {
    extraConfig = ''
      reverse_proxy ${route.upstream}
    '';
  }) settings.routes;
in
{
  options.services.hanixRegistryIngress = {
    enable = lib.mkEnableOption "the HaNix registry ingress provider";
    routes = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule ({ ... }: {
        options.upstream = lib.mkOption {
          type = lib.types.strMatching "https?://[^[:space:]]+";
          description = "Verified application endpoint consumed by Caddy.";
        };
      }));
      default = { };
      description = "Domain names and verified application endpoints.";
    };
  };

  config = lib.mkIf settings.enable {
    assertions = [
      {
        assertion = settings.routes != { };
        message = "at least one ingress route is required when ingress is enabled";
      }
    ];
    services.caddy.enable = true;
    services.caddy.globalConfig = "auto_https off";
    services.caddy.virtualHosts = routeConfig;
  };
}
