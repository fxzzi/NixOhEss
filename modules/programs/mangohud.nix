{
  pkgs,
  config,
  lib,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkOption
    types
    mkIf
    generators
    concatStringsSep
    ;
  cfg = config.cfg.programs.mangohud;

  # If VRR is enabled, cap FPS slightly *below* the refresh rate, so frames don't arrive before the display is ready
  # for them. With FIFO they would queue up and add significant latency. With immediate/mailbox they only wait or get
  # dropped, which hurts frame pacing. Don't do this on fixed refresh rate displays, it would cause periodic stutters.
  # This is the community-derived formula for the cap Reflex uses. It always leaves 1/3600s (~0.28ms) of slack per frame.
  # see: <https://forums.blurbusters.com/viewtopic.php?p=125714>
  fpsLimit =
    let
      rr = cfg.refreshRate;
    in
    if config.cfg.programs.hyprland.hlConfig.misc.vrr != 0 then
      rr * 3600.0 / (rr + 3600)
    else
      rr;
in
{
  options.cfg.programs.mangohud = {
    enable = mkEnableOption "MangoHud";
    enableSessionWide = mkEnableOption "MangoHud for all Vulkan apps";
    refreshRate = mkOption {
      type = types.nullOr types.ints.positive;
      default = null;
      description = ''
        The refresh rate of your monitor, which games will be locked to.
        If VRR is enabled in Hyprland, the limit is set slightly lower.
        If this option is left at `null`, no FPS limit will be set.
      '';
    };
  };
  config = mkIf cfg.enable {
    environment.sessionVariables = mkIf cfg.enableSessionWide {
      MANGOHUD = 1;
    };
    hj = {
      # mangohud with some patches for hdr
      packages = [ pkgs.azzipkgs.mangohud-patched ];
      xdg.config.files = {
        "MangoHud/MangoHud.conf" = {
          generator = generators.toKeyValue { };
          value = {
            blacklist = concatStringsSep "," [
              "mpv"
              "librewolf"
              "discord-phoenix"
            ];
            text_outline_thickness = 1;
            font_size_small = 14;
            # normally this is #000000, but it isn't correctly
            # tonemapped in HDR. So lighten it ourselves
            text_outline_color = 262626;
            fps_limit = mkIf (cfg.refreshRate != null) "${toString fpsLimit},0";
            gl_vsync = 0;
            vulkan_present_mode = "immediate";
            preset = "0,1,2";
            toggle_hud = "Shift_R+F12";
            toggle_hud_position = "Shift_R+F11";
            toggle_preset = "Shift_R+F10";
            toggle_logging = ""; # disable logging bind
          };
        };
        "MangoHud/presets.conf" =
          let
            mono = "${pkgs.nerd-fonts.lilex}/share/fonts/truetype/NerdFonts/Lilex/LilexNerdFont-Regular.ttf";
            sans = "${pkgs.inter}/share/fonts/truetype/InterVariable.ttf";
            common = {
              font_size = 20;
              font_file = mono;
              background_alpha = 0.42;
              hud_no_margin = 1;
              gpu_stats = 1;
              gpu_core_clock = 1;
              gpu_mem_clock = 1;
              gpu_temp = 1;
              gpu_power = 1;
              vram = 1;
              fps = 1;
              frame_timing = 1;
              cpu_mhz = 1;
              cpu_stats = 1;
              cpu_temp = 1;
              cpu_power = 1;
              ram = 1;
            };
          in
          {
            generator = generators.toINI { };
            value = {
              "preset 0" = {
                font_file = sans;
                font_size = 15;
                text_outline = false;
                alpha = 0.5;
                fps_only = 1;
                background_alpha = 0;
                hud_no_margin = 1;
                hud_compact = 1;
                cellpadding_y = -0.5;
              };
              "preset 1" = common;
              "preset 2" = common // {
                core_load = 1;
              };
            };
          };
      };
    };
  };
}
