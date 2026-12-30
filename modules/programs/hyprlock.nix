{
  lib,
  pkgs,
  config,
  self,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.cfg.programs.hyprlock;
  land = config.cfg.programs.hyprland;
in
{
  options.cfg.programs.hyprlock.enable = mkEnableOption "hyprlock";
  config = mkIf cfg.enable {
    # Hyprlock needs PAM access to authenticate, else it fallbacks to su
    security.pam.services.hyprlock = { };
    hj = {
      packages = [
        pkgs.hyprlock
      ];
      xdg.config.files."hypr/hyprlock.conf" = {
        generator = self.lib.generators.toHyprconf;
        value = {
          importantPrefixes = [ "bezier" ];
          attrs = {
            general = {
              hide_cursor = true;
              ignore_empty_input = true;
              compositor_fade = true;
            };
            bezier = [
              "almostLinear, 0.5, 0.5, 0.75, 1"
            ];
            animations = {
              inherit (land.hlConfig.animations) enabled;

              animation = [
                "fadeIn, 1, 2, almostLinear"
                "fadeOut, 1, 2, almostLinear"
              ];
            };
            background = [
              {
                monitor = "";
                path = "~/.local/state/wallpaper";
                blur_size = 2;
                blur_passes = 4;
                contrast = 0.85;
                brightness = 0.3;
                vibrancy = 0.3;
              }
            ];
            input-field = [
              {
                monitor = land.defaultMonitor;
                size = "350, 45";
                outline_thickness = 2;
                dots_size = 0.25; # Scale of input-field height, 0.2 - 0.8
                dots_spacing = 0.66; # Scale of dots' absolute size, 0.0 - 1.0
                dots_center = true;
                outer_color = "0xff1a1b26";
                inner_color = "0xff1a1b26";
                font_color = "0xffc8d3f6";
                capslock_color = "0xffff966c";
                placeholder_text = "Password..."; # Text rendered when empty
                fail_text = "Incorrect.";
                font_family = "monospace Bold Italic";
                hide_input = false;
                position = "0, 120";
                halign = "center";
                valign = "bottom";
              }
            ];

            label = [
              {
                monitor = land.defaultMonitor;
                text = ''cmd[update:1000] echo "$(date +"%H:%M:%S")"'';
                color = "0xffc8d3f5";
                font_size = 72;
                font_family = "monospace Bold";
                shadow_passes = 2;
                shadow_size = 2;
                position = "0, 40";
                halign = "center";
                valign = "center";
              }
              {
                monitor = land.defaultMonitor;
                text = ''cmd[update:60000] echo "$(date +'%A, %-d %B')"'';
                color = "0xffc8d3f5";
                font_size = 24;
                font_family = "monospace Bold";
                shadow_passes = 2;
                shadow_size = 2;
                position = "0, -40";
                halign = "center";
                valign = "center";
              }
              {
                monitor = land.defaultMonitor;
                text = "";
                color = "0xffc8d3f5";
                font_size = 42;
                font_family = "Lilex Nerd Font Propo";
                shadow_passes = 2;
                shadow_size = 2;
                position = "0, 40";
                halign = "center";
                valign = "bottom";
              }
            ];
          };
        };
      };
    };
  };
}
