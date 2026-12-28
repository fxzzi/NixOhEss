{
  config,
  lib,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.cfg.hardware.zenergy;
in
{
  options.cfg.hardware.zenergy.enable = mkEnableOption "CPU power and motherboard sensors";
  config = mkIf cfg.enable {
    boot = {
      kernelModules = [ "nct6775" ];
      extraModulePackages = with config.boot.kernelPackages; [ zenergy ]; # provides power readings
    };
  };
}
