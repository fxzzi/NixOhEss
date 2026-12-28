{
  self,
  lib,
  pkgs,
  config,
  inputs,
  ...
}:
let
  inherit (lib)
    generators
    mkEnableOption
    mkOption
    mkIf
    optionalString
    types
    ;
  cfg = config.cfg.programs.hyprland;
  system = pkgs.stdenv.hostPlatform.system;
  hyprlandSet = if cfg.useGit then inputs.hyprland.packages.${system} else pkgs;

  selfPkgs = self.packages.${system};
  inherit (pkgs) azzipkgs;

  # values exposed to the lua config as the global `nix` table.
  nixVars = {
    inherit (config.cfg.core) isLaptop;
    monitors = {
      default = cfg.defaultMonitor;
      secondary = cfg.secondaryMonitor; # nil in lua if unset
    };
  };
in
{
  options.cfg.programs.hyprland = {
    enable = mkEnableOption "Hyprland";
    useGit = mkOption {
      type = types.bool;
      default = false;
      description = "Use the git version of Hyprland.";
    };
    defaultMonitor = mkOption {
      type = types.str;
      default = "DP-1";
      description = "Sets the default monitor for Hyprland and hyprlock.";
    };
    secondaryMonitor = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "Sets the secondary monitor for Hyprland.";
    };
    extraConfig = mkOption {
      type = types.str;
      default = "";
      description = "Extra lua configuration for Hyprland.";
    };
  };
  config = mkIf cfg.enable {
    programs.hyprland = {
      enable = true;
      package = hyprlandSet.hyprland;
      portalPackage = hyprlandSet.xdg-desktop-portal-hyprland;
    };
    hj.packages = [
      pkgs.grim
      pkgs.slurp
      pkgs.still
      pkgs.libcanberra-gtk3
      pkgs.playerctl
      pkgs.swappy
      pkgs.xrandr
      azzipkgs.audio
      # laptop uses brightnessctl, desktop uses hyprsunset
      (if config.cfg.core.isLaptop then azzipkgs.brightness-laptop else azzipkgs.brightness)
      selfPkgs.random-wall
    ];
    hj.xdg.config.files = {
      "hypr/hyprland.lua".text = # lua
        ''
          -- values from nix, used by the files in ./lua
          nix = ${generators.toLua { } nixVars}

          ${optionalString config.cfg.programs.wallust.enable ''
            require("colors_hyprland")
          ''}
          -- apply the hl.config block from nix
          hl.config(${generators.toLua { } cfg.hlConfig})

          -- load everything in ./lua
          require("${./lua}/*")

          -- extra text config
          ${cfg.extraConfig}
        '';
      "wallust/wallust.toml" = mkIf config.cfg.programs.wallust.enable {
        value.templates.hyprland = {
          target = "~/.config/hypr/colors_hyprland.lua";
          template = pkgs.writeText "colors_hyprland.lua" ''
            hl.config(${
              generators.toLua { } {
                general.col = {
                  active_border = "rgb({{color4 | strip}})";
                  inactive_border = "rgba({{color0 | strip}}ff)";
                };
              }
            })
          '';
        };
      };
    };
  };
}
