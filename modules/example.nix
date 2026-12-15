{ config, lib, pkgs, ... }:

let
  settings = config.services.hanixExample;
in
{
  options.services.hanixExample = {
    enable = lib.mkEnableOption "the example HaNix app";
    port = lib.mkOption { type = lib.types.port; default = 8080; };
    bind = lib.mkOption { type = lib.types.str; default = "127.0.0.1"; };
    fail = lib.mkOption { type = lib.types.bool; default = false; };
  };

  config = lib.mkIf settings.enable {
    systemd.services.hanix-example = {
      description = "HaNix deterministic reference application";
      serviceConfig = {
        ExecStart = if settings.fail
          then "${pkgs.coreutils}/bin/false"
          else "${pkgs.python3}/bin/python -m http.server ${toString settings.port} --bind ${settings.bind}";
        StateDirectory = "hanix-example";
        WorkingDirectory = "/var/lib/hanix-example";
        Restart = "on-failure";
        RestartSec = "1s";
      };
    };
  };
}
