{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.cfg.programs.lutris;
in
{
  options.cfg.programs.lutris.enable = mkEnableOption "lutris";
  config = mkIf cfg.enable {
    hj = {
      packages = [
        (pkgs.lutris.override {
          steamSupport = false;
          extraLibraries = p: [
            # ToTK recomp
            p.libdecor
          ];
        })
      ];
      xdg.data.files = {
        "lutris/system.yml" = {
          generator = lib.generators.toYAML { };
          value = {
            system = {
              env = {
                # so that game window classes are set to `steam_app_lutris`
                GAMEID = "umu-lutris";
                OBS_VKCAPTURE = mkIf config.cfg.programs.obs-studio.enable "1";
              };
              mangohud = config.cfg.programs.mangohud.enable;
            };
          };
        };
        "lutris/runners/wine.yml" = {
          generator = lib.generators.toYAML { };
          value = {
            wine = {
              # we use ntsync
              esync = false;
              fsync = false;
              fsr = false;
              # picked up from Steam/compatibilitytools.d
              version = mkIf config.cfg.programs.proton.enable "GE-Proton";
            };
          };
        };
      };
    };
  };
}
