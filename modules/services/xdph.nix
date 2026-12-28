{
  config,
  lib,
  self,
  ...
}:
let
  inherit (lib) mkIf;
in
{
  config = mkIf config.cfg.programs.hyprland.enable {
    xdg = {
      # seems to help steam wanting to use chromium for some reason
      portal.xdgOpenUsePortal = true;
    };
    hj.xdg.config.files."hypr/xdph.conf" = {
      generator = self.lib.generators.toHyprlang { };
      value = {
        screencopy.max_fps = 60; # don't need to capture more than this
      };
    };
  };
}
