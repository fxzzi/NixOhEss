{
  lib,
  config,
  pkgs,
  inputs,
  self,
  ...
}:
let
  inherit (lib)
    genAttrs'
    getExe
    mkEnableOption
    mkIf
    nameValuePair
    ;
  cfg = config.cfg.services.ags;
  pkg = inputs.rags.packages.${pkgs.stdenv.hostPlatform.system}.agsNoTypes;

  files = [
    "config.js"
    "style.css"
    "icons"
    "bar"
    "windows"
    "lib"
  ];
in
{
  options.cfg.services.ags.enable = mkEnableOption "ags";
  config = mkIf cfg.enable {
    hj = {
      packages = [
        pkg
      ];
      xdg.config.files = genAttrs' files (name: nameValuePair "ags/${name}" { source = ./${name}; }) // {
        "wallust/wallust.toml" = mkIf config.cfg.programs.wallust.enable {
          value.templates.ags = {
            target = "~/.config/ags/colors_ags.css";
            template = pkgs.writeText "colors_ags.css" ''
              @define-color background rgba({{background | rgb}},0.8);
              @define-color foreground {{foreground}};
              @define-color color0 {{color0}};
              @define-color color4 {{color4}};
              @define-color color6 {{color6}};
              @define-color color8 {{color8}};
            '';
          };
        };
      };

      systemd.services.ags = self.lib.mkGraphicalService {
        description = "Aylur's GTK Shell";
        exec = getExe pkg;
        extra = {
          # inherit the session's PATH instead of the minimal default one, so
          # commands it spawns (wallust-script, hyprctl, wallust hooks) are found
          enableDefaultPath = false;
          restartTriggers = map (name: ./${name}) files ++ [
            config.hj.xdg.data.files."walls".source
            pkg
          ];
        };
      };
    };
    security.polkit.enable = true;
    services.upower.enable = config.cfg.core.isLaptop;
  };
}
