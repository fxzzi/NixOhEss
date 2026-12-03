{
  config,
  lib,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.cfg.services.printing;
in
{
  options.cfg.services.printing.enable = mkEnableOption "printing";
  config = mkIf cfg.enable {
    services = {
      avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;
      };
      printing.enable = true;
    };
    # stop before cupsd on shutdown, else cups-browsed hangs
    systemd.services.cups-browsed.after = [ "cups.service" ];
  };
}
