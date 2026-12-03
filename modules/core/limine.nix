{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (lib) mkOption types optionalString;
  cfg = config.cfg.core.limine;
in
{
  options = {
    cfg.core.limine.timeout = mkOption {
      type = types.number;
      default = 5;
      description = ''
        Sets the timeout in seconds for the boot menu to automatically continue.
        Setting to < 1 will also enable quiet boot.
      '';
    };
  };
  config = {
    boot = {
      loader = {
        efi.canTouchEfiVariables = true;
        limine = {
          enable = true;
          maxGenerations = 8;
          style = {
            wallpaperStyle = "centered";
            wallpapers = map (file: "${inputs.walls}/images/${file}") [
              "alpenglow-peaks.jpg"
              "cherry-blossom.jpg"
              "fuji.jpg"
              "misty-forest-river.jpg"
              "mountain-range-sunset.jpg"
              "mount-cook-pink-sky.jpg"
              "mount-fuji-city-lights.jpg"
              "snowy-peaks-golden-hour.jpg"
            ];
            interface = {
              resolution = "max";
              helpHidden = true;
              branding = "Limine Bootloader";
            };
            graphicalTerminal = {
              font.scale = "2x2";
              # don't have any margin around the background colour
              margin = -1;
              marginGradient = -1;
              # darken the wallpapers
              background = "33080808";
              foreground = "B9C1D6";
            };
          };
          extraEntries = ''
            /Windoesn't
                protocol: efi
                path: boot():/EFI/Microsoft/Boot/bootmgfw.efi
          '';
          extraConfig = ''
            timeout: ${toString cfg.timeout}
            ${optionalString (cfg.timeout < 1) "quiet: yes"}
          '';
        };
      };
    };
  };
}
