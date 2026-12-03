{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf getExe;
  cfg = config.cfg.services.mpd.notification;
  pkg = pkgs.mpd-notification.overrideAttrs {
    src = inputs.mpd-notification;
    version = "0-unstable-${builtins.substring 0 8 inputs._meta.mpd-notification.rev}";
  };
in
{
  options.cfg.services.mpd.notification.enable = mkEnableOption "mpd-notification";
  config = mkIf cfg.enable {
    hj = {
      xdg.config.files."mpd-notification.conf" = {
        generator = lib.generators.toKeyValue { };
        value = {
          music-dir = "${config.hj.directory}/Music";
          scale = 96;
          timeout = 3;
          text-topic = "Now Playing";
          text-play = " %t\\n %a";
          # don't show these notifications
          text-pause = "";
          text-stop = "";
        };
      };
      systemd.services.mpd-notification = {
        description = "Notify about tracks played by mpd ";
        documentation = [ "https://github.com/eworm-de/mpd-notification" ];
        wantedBy = [ "mpd.service" ];
        requires = [ "mpd.service" ];
        after = [ "mpd.service" ];
        # make sure it starts and stops with mpd
        partOf = [ "mpd.service" ];
        serviceConfig = {
          Restart = "on-failure";
          ExecStart = "${getExe pkg}";
        };
        restartTriggers = [
          config.hj.xdg.config.files."mpd-notification.conf".source
          pkg
        ];
      };
    };
  };
}
