{ config, lib, ... }:
let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.cfg.programs.zoxide;
in
{
  options.cfg.programs.zoxide.enable = mkEnableOption "zoxide as a replacement for cd";
  config.programs.zoxide = mkIf cfg.enable {
    enable = true;
    flags = [ "--cmd cd" ];
  };
}
