{
  lib,
  pkgs,
  config,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkIf
    getExe
    optionalString
    ;
  cfg = config.cfg.services.mpd;
in
{
  options.cfg.services.mpd.enable = mkEnableOption "mpd";
  config = mkIf cfg.enable {
    hj = {
      packages = [
        pkgs.mpd
      ];
      xdg.config.files."mpd/mpd.conf".text = ''
        music_directory "~/Music"
        state_file "~/.local/state/mpd/state"
        sticker_file "~/.local/state/mpd/sticker.sql"

        bind_to_address "localhost"
        zeroconf_enabled "no"
        ${optionalString (!config.cfg.core.isLaptop) ''
          auto_update "yes"
        ''}

        audio_output {
          type "pipewire"
          name "PipeWire Sound Server"
        }

        # opus decoder incorrectly applies replaygain
        decoder {
          plugin "opus"
          enabled "no"
        }

        replaygain "auto"
        replaygain_preamp "4"
        replaygain_missing_preamp "-10"
        restore_paused "yes"
      '';
      systemd.services.mpd = {
        description = "Music Player Daemon";
        wantedBy = [
          "default.target"
        ];
        serviceConfig = {
          Restart = "always";
          ExecStart = "${getExe pkgs.mpd} --systemd";
        };
        restartTriggers = [
          config.hj.xdg.config.files."mpd/mpd.conf".source
          pkgs.mpd
        ];
      };
    };
  };
}
