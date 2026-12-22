{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf;
  cfg = config.cfg.services.lact;
in
{
  options.cfg.services.lact.enable = mkEnableOption "lact";
  config = mkIf cfg.enable {
    services.lact = {
      enable = true;
      package = pkgs.lact.overrideAttrs {
        version = inputs._meta.lact.version;
        src = inputs.lact;
        cargoDeps = pkgs.rustPlatform.importCargoLock {
          lockFile = "${inputs.lact}/Cargo.lock";
          allowBuiltinFetchGit = true;
        };
      };
    };
  };
}
