{
  pkgs,
  config,
  lib,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.cfg.hardware.scanning;
in
{
  options.cfg.hardware.scanning.enable = mkEnableOption "document scanning";
  config = mkIf cfg.enable {
    hardware.sane = {
      enable = true;
      extraBackends = [ pkgs.sane-airscan ];
    };
    environment.systemPackages = [ pkgs.simple-scan ];
    users.users.${config.cfg.core.username}.extraGroups = [
      "scanner"
      "lp"
    ];
  };
}
