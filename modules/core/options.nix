{ lib, ... }:
let
  inherit (lib) mkEnableOption mkOption types;
in
{
  options.cfg.core = {
    isLaptop = mkEnableOption "laptop-specific tweaks";
    smoothScroll = mkOption {
      type = types.bool;
      default = true;
      description = "Enable smooth scrolling in browsers and electron apps.";
    };
    keyLayout = mkOption {
      type = types.str;
      default = "us";
      description = "Sets the keyboard layout for the console (TTY).";
    };
  };
}
