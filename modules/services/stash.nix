{
  lib,
  config,
  pkgs,
  self,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf getExe;
  cfg = config.cfg.services.stash;
in
{
  options.cfg.services.stash.enable = mkEnableOption "the stash clipboard manager";
  config = mkIf cfg.enable {
    hj = {
      # provides wl-copy/wl-paste too
      packages = [ pkgs.stash-clipboard ];
      systemd.services.stash-clipboard = self.lib.mkGraphicalService {
        description = "Stash clipboard manager";
        exec = "${getExe pkgs.stash-clipboard} --max-items 24 --min-size 2 watch";
        extra.restartTriggers = [ pkgs.stash-clipboard ];
      };
    };
  };
}
