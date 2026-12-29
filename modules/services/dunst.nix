{
  lib,
  config,
  pkgs,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkIf
    getExe
    getExe'
    ;
  cfg = config.cfg.services.dunst;
in
{
  options.cfg.services.dunst.enable = mkEnableOption "the dunst notification daemon";
  config = mkIf cfg.enable {
    hj = {
      packages = [
        pkgs.dunst
      ];
      xdg.config.files = {
        "dunst/dunstrc" = {
          generator = lib.generators.toINI { };
          value = {
            global = {
              follow = "mouse";
              width = "(224,512)";
              origin = "top-right";
              offset = "(11,6)";
              notification_limit = 0;
              progress_bar = true;
              progress_bar_height = 8;
              progress_bar_frame_width = 0;
              progress_bar_corner_radius = 4;
              corner_radius = 6;
              icon_corner_radius = 6;
              indicate_hidden = true;
              separator_height = 2;
              padding = 8;
              horizontal_padding = 8;
              text_icon_padding = 10;
              frame_width = 2;
              gap_size = 2;
              separator_color = "frame";
              sort = true;
              font = "monospace 12";
              markup = "full";
              format = "<b>%s</b>\\n%b";
              alignment = "left";
              vertical_alignment = "center";
              show_age_threshold = 30;
              ellipsize = "end";
              stack_duplicates = true;
              show_indicators = false;
              enable_recursive_icon_lookup = true;
              icon_position = "left";
              min_icon_size = 48;
              max_icon_size = 96;
              icon_theme = "Papirus-Dark, Papirus";
              sticky_history = true;
              history_length = 25;
              dmenu = "fuzzel -d";
              browser = "librewolf";
              always_run_script = true;
              layer = "overlay";
              mouse_left_click = "close_current";
              mouse_middle_click = "do_action, close_current";
              mouse_right_click = "close_all";
            };
            urgency_low = {
              timeout = 2;
            };
            urgency_normal = {
              timeout = 4;
            };
            urgency_critical = {
              timeout = 6;
            };
          };
        };
        # rules apply in order, a drop-in keeps these after global and urgency_*
        "dunst/dunstrc.d/50-rules.conf" = {
          generator = lib.generators.toINI { };
          value = {
            screenshot = {
              appname = "screenshot";
              max_icon_size = 192;
              timeout = 3;
            };
            audio = {
              appname = "audio";
              timeout = 2;
            };
            brightness = {
              appname = "brightness";
              timeout = 2;
            };
            mpd-notification = {
              appname = "mpd-notification";
              format = "%b"; # the title is already in the body
              word_wrap = false;
            };
            qbittorrent-ioerror-hide = {
              # qbittorrent shows an I/O error notification when you have
              # deselected files in a torrent and it tries to seed it.
              # That's annoying. Please don't do that.
              appname = "qBittorrent";
              summary = "I/O Error";
              skip_display = true;
            };
          };
        };
        "wallust/wallust.toml" = mkIf config.cfg.programs.wallust.enable {
          value = {
            hooks.dunst = "dunstctl reload";
            templates.dunst = {
              target = "~/.config/dunst/dunstrc.d/99-colors.conf";
              template = pkgs.writeText "99-colors.conf" (
                lib.generators.toINI { } (
                  let
                    # colors must be quoted, otherwise dunst reads the # as a comment
                    urgency = {
                      background = ''"{{background}}CC"'';
                      foreground = ''"{{foreground}}"'';
                    };
                  in
                  {
                    global = {
                      frame_color = ''"{{color4}}"'';
                      highlight = ''"{{color4}}"'';
                    };
                    urgency_low = urgency;
                    urgency_normal = urgency;
                    urgency_critical = urgency // {
                      frame_color = ''"{{color1}}"'';
                    };
                  }
                )
              );
            };
          };
        };
      };
      systemd.services.dunst = {
        unitConfig = {
          Description = "Dunst notification daemon";
          After = [ "graphical-session-pre.target" ];
          PartOf = [ "graphical-session.target" ];
        };
        serviceConfig = {
          Type = "dbus";
          BusName = "org.freedesktop.Notifications";
          ExecStart = getExe pkgs.dunst;
          ExecReload = "${getExe' pkgs.dunst "dunstctl"} reload";
        };
        restartTriggers = [ pkgs.dunst ];
        reloadTriggers = [
          config.hj.xdg.config.files."dunst/dunstrc".source
          config.hj.xdg.config.files."dunst/dunstrc.d/50-rules.conf".source
        ];
      };
    };
  };
}
