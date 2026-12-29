{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf getExe;
  cfg = config.cfg.services.mpd.notification;
in
{
  options.cfg.services.mpd.notification.enable = mkEnableOption "song notifications for mpd";
  config = mkIf cfg.enable {
    hj = {
      xdg.config.files."mpd-notification.conf" = {
        generator = lib.generators.toKeyValue { };
        value = {
          music-dir = "${config.hj.directory}/Music";
          scale = 96;
          timeout = 5;
          text-topic = "Now Playing";
          text-play = " %t\\n %a\\n <i>%A</i>";
          # don't show these notifications
          text-pause = "";
          text-stop = "";
        };
      };
      systemd.services.mpd-notification = {
        description = "Notify about tracks played by mpd ";
        documentation = [ "https://github.com/eworm-de/mpd-notification" ];
        wantedBy = [ "mpd.service" ];
        bindsTo = [ "mpd.service" ];
        after = [ "mpd.service" ];
        serviceConfig = {
          Type = "notify";
          Restart = "on-failure";
          ExecStart = getExe pkgs.mpd-notification;
        };
        restartTriggers = [
          config.hj.xdg.config.files."mpd-notification.conf".source
          pkgs.mpd-notification
        ];
      };
    };
  };
}
