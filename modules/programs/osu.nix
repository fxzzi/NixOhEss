{
  lib,
  config,
  pkgs,
  inputs,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkIf
    concatStringsSep
    optional
    ;
  cfg = config.cfg.programs.osu;
  otd = config.hardware.opentabletdriver;
  # osu!lazer needs to be up to date. fuf's nix-gaming repo
  # updates it faster and more regularly than nixpkgs.
  osu = pkgs.callPackage "${inputs.nix-gaming}/pkgs/osu-lazer-bin" {
    osu-mime = pkgs.callPackage "${inputs.nix-gaming}/pkgs/osu-mime" { };
    releaseStream = "tachyon";
    command_prefix = concatStringsSep " " (
      [
        "env --unset=PIPEWIRE_LATENCY"
        # use the in game FPS limiter instead
        "MANGOHUD_FPS_LIMIT=0"
        # let the game control vsync, its VRR mode relies on it
        "MANGOHUD_CONFIG=read_cfg,gl_vsync=-2"

        # lazer uses sdl2 by default
        "OSU_SDL3=1"

        # force entire pipewire graph to output to 64/44100
        "PIPEWIRE_QUANTUM=64/44100"
        # period bytes are 2x the quantum.
        ''PIPEWIRE_ALSA="{ alsa.buffer-bytes=768 alsa.period-bytes=128 }"''

      ]
      ++ optional config.cfg.programs.obs-studio.enable "obs-gamecapture"
      ++ optional config.cfg.programs.mangohud.enable "mangohud"
    );
  };
in
{
  options.cfg.programs.osu.enable = mkEnableOption "osu!lazer";

  config = mkIf cfg.enable {
    environment.systemPackages = [ osu ];

    # if otd is disabled, still allow the osu internal tablet driver to work.
    services.udev.packages = mkIf (!otd.enable) [ otd.package ];
    boot.blacklistedKernelModules = mkIf (!otd.enable) otd.blacklistedKernelModules;
  };
}
