{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf getExe;
  cfg = config.cfg.services.mpd.mpris;
  pkg = pkgs.mpd-mpris;
in
{
  options.cfg.services.mpd.mpris.enable = mkEnableOption "MPRIS support for mpd";
  config = mkIf cfg.enable {
    hj.systemd.services.mpd-mpris = {
      description = "MPRIS bridge for MPD";
      documentation = [ "https://github.com/natsukagami/mpd-mpris" ];
      wantedBy = [ "mpd.service" ];
      bindsTo = [ "mpd.service" ];
      after = [ "mpd.service" ];
      serviceConfig = {
        Restart = "on-failure";
        ExecStart = "${getExe pkg} -no-instance";
      };
      restartTriggers = [ pkg ];
    };
  };
}
