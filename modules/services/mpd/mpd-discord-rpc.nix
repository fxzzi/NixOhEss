{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf getExe;
  cfg = config.cfg.services.mpd.discord-rpc;
in
{
  options.cfg.services.mpd.discord-rpc.enable = mkEnableOption "Discord rich presence for mpd";
  config = mkIf cfg.enable {
    hj = {

      xdg.config.files."discord-rpc/config.toml" = {
        generator = (pkgs.formats.toml { }).generate "config.toml";
        value = {
          hosts = [ "localhost:6600" ];
          format = {
            details = "$title";
            state = "$artist";
            timestamp = "both";
            large_image = "notes";
            large_text = "$album";
            small_image = "";
            small_text = "";
            display_type = "state";
          };
        };
      };

      systemd.services.mpd-discord-rpc = {
        description = "Discord Rich Presence for MPD";
        documentation = [ "https://github.com/JakeStanger/mpd-discord-rpc" ];
        wantedBy = [ "mpd.service" ];
        bindsTo = [ "mpd.service" ];
        after = [ "mpd.service" ];
        serviceConfig = {
          Restart = "on-failure";
          RestartSec = 5;
          ExecStart = getExe pkgs.mpd-discord-rpc;
        };
        restartTriggers = [
          config.hj.xdg.config.files."discord-rpc/config.toml".source
          pkgs.mpd-discord-rpc
        ];
      };
    };
  };
}
