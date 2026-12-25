{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkIf
    generators
    optionalAttrs
    concatStringsSep
    ;

  vrr = config.cfg.programs.hyprland.hlConfig.misc.vrr != 0;
in
{
  options.cfg.programs.mpv.enable = mkEnableOption "mpv";
  config = mkIf config.cfg.programs.mpv.enable {
    hj = {
      packages = [
        (pkgs.mpv.override {
          scripts = [
            pkgs.mpvScripts.builtins.autoload
          ];
        })
      ];
      xdg.config.files = {
        "mpv/mpv.conf" = {
          generator = generators.toINIWithGlobalSection { };
          value = {
            globalSection = {
              save-position-on-quit = "yes";
              # dim subs in hdr
              image-subs-hdr-peak = 5000;
              sub-hdr-peak = 150;
              hwdec = "vulkan,auto";
              video-sync = if vrr then "audio" else "display-resample";
              volume-max = 150;
              script-opts = "stats-font_size=16,stats-border_size=1";

              keep-open = "always";
              reset-on-next-file = "pause";
              fs = "yes";
              alang = "ja,en,eng";
              slang = "en,eng";
              sub-scale = 0.75;
              sub-font = "sans-serif";
              sub-scale-with-window = "yes";
              cursor-autohide = 1000;
            };

            sections = {
              # target mode follows hyprland's SDR description and never triggers
              # auto HDR, so pass HDR through and let hyprland tonemap
              hdr = {
                profile-cond = ''get("video-params/gamma") == "pq" or get("video-params/gamma") == "hlg"'';
                profile-restore = "copy";
                target-colorspace-hint-mode = "source";
              };
              downmix-multichannel = {
                profile-cond = ''get("audio-params/channel-count", 0) > 2'';
                profile-restore = "copy";
                # apply the mastering DRC embedded in (E-)AC-3
                ad-lavc-ac3drc = 1;
                # `<` renormalises gains to avoid clipping; channels missing from the layout are ignored
                af = concatStringsSep "," [
                  "lavfi=[pan=stereo|FL<0.6*FC+0.35*FL+0.35*SL+0.35*BL+0.1*LFE|FR<0.6*FC+0.35*FR+0.35*SR+0.35*BR+0.1*LFE]"
                  "lavfi=[acompressor=threshold=-24dB:ratio=3:attack=10:release=250:makeup=4dB]"
                  "lavfi=[alimiter=limit=0.95:level=disabled]"
                ];
              };
            }
            // optionalAttrs vrr {
              # repeat low fps video 3x (24fps -> 72hz) to stay above the VRR minimum
              low-fps-vrr = {
                profile-cond = ''get("container-fps", 0) > 22 and get("container-fps", 0) < 26'';
                profile-restore = "copy";
                vf = "fps=fps=3*source_fps";
              };
            };
          };
        };
        "mpv/input.conf".text = ''
          MOUSE_BTN0 show-progress
          MOUSE_BTN0_DBL cycle fullscreen
          MOUSE_BTN2 cycle pause
          RIGHT osd-msg-bar seek +5 relative+keyframes
          LEFT osd-msg-bar seek -5 relative+keyframes
          SHIFT+RIGHT osd-msg-bar seek +1 relative+exact
          SHIFT+LEFT osd-msg-bar seek -1 relative+exact
          CTRL+RIGHT frame-step ; show-text "Frame: ''${estimated-frame-number} / ''${estimated-frame-count}"
          CTRL+LEFT frame-back-step ; show-text "Frame: ''${estimated-frame-number} / ''${estimated-frame-count}"
          UP osd-msg-bar seek +30 relative+keyframes
          DOWN osd-msg-bar seek -30 relative+keyframes
          SHIFT+UP osd-msg-bar seek +120 relative+keyframes
          SHIFT+DOWN osd-msg-bar seek -120 relative+keyframes
          PGUP osd-msg-bar seek +600 relative+keyframes
          PGDWN osd-msg-bar seek -600 relative+keyframes
          SHIFT+PGUP osd-msg-bar seek +1200 relative+keyframes
          SHIFT+PGDWN osd-msg-bar seek -1200 relative+keyframes
          - add volume -2 ; show-text "Volume: ''${volume}"
          = add volume +2 ; show-text "Volume: ''${volume}"
          Q quit
          i script-binding stats/display-stats
          I script-binding stats/display-stats-toggle
          o cycle-values osd-level 3 1
          p cycle-values video-rotate 90 180 270 0
          a cycle audio
          s cycle sub
          S cycle sub-visibility
          CTRL+s cycle secondary-sid
          l cycle-values loop-file yes no ; show-text "''${?=loop-file==inf:Looping enabled (file)}''${?=loop-file==no:Looping disabled (file)}"
          ESC cycle fullscreen
          SPACE cycle pause
          m cycle mute
        '';
      };
    };
    xdg.mime.defaultApplications = {
      "video/*" = "mpv.desktop";
      "audio/*" = "mpv.desktop";
    };
  };
}
