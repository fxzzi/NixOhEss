{
  pkgs,
  lib,
  config,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf getExe;
  cfg = config.cfg.programs.obs-studio;
in
{
  options.cfg.programs.obs-studio = {
    enable = mkEnableOption "obs-studio";
  };
  config = mkIf cfg.enable {
    programs.obs-studio = {
      enable = true;
      plugins = with pkgs.obs-studio-plugins; [
        obs-vkcapture
        obs-pipewire-audio-capture
        obs-wayland-hotkeys
        pkgs.azzipkgs.obs-kmscap
      ];
    };

    # obs-kmscap's helper needs CAP_SYS_ADMIN to grab framebuffers from other
    # processes
    security.wrappers.obs-kmscap-helper = {
      source = getExe pkgs.azzipkgs.obs-kmscap;
      capabilities = "cap_sys_admin+ep";
      owner = "root";
      group = "root";
    };
  };
}
