{ config, pkgs, ... }: {
  services.lact.enable = true;
  hardware.opentabletdriver.enable = true;

  cfg = {
    core = {
      smoothScroll = false;
      limine.timeout = 0.25;
    };
    hardware = {
      nvidia.enable = true;
      zenergy.enable = true;
      v4l2.enable = true;
      # bluetooth.enable = true;
      # scanning.enable = true;
    };
    services = {
      ags.enable = true;
      # kdeconnect.enable = true;
      stash.enable = true;
      mullvad.enable = true;
      gcr-ssh-agent.enable = true;
      pipewire = {
        enable = true;
        rnnoise = {
          enable = true;
          vadThreshold = 97;
          vadGracePeriod = 50;
        };
      };
      ananicy.enable = true;
      syncthing.enable = true;
      mpd = {
        enable = true;
        discord-rpc.enable = true;
        notification.enable = true;
        mpris.enable = true;
      };
      hypridle = {
        enable = true;
        lockTimeout = 480;
        suspendTimeout = 0;
      };
      hyprpaper.enable = true;
      hyprsunset.enable = true;
      dunst.enable = true;
      greetd.enable = true;
      printing.enable = true;
    };
    programs = {
      gamescope.enable = true;
      osu.enable = true;
      proton = {
        enable = true;
        packages = [
          pkgs.proton-ge-bin
          pkgs.proton-cachyos-bin
          pkgs.proton-wineland-bin
        ];
        environmentVariables = {
          PROTON_FORCE_HDR = 1; # autoHDR for proton-ge
          DXVK_HDR = 1; # autoHDR for proton-cachyos
        };
      };
      mangohud = {
        enable = true;
        refreshRate = 280;
      };

      nvf.enable = true;
      steam.enable = true;
      prismlauncher = {
        enable = true;
        # waywall.enable = true;
      };
      lutris.enable = true;
      adb.enable = true;
      mpv = {
        enable = true;
        targetPeak = 1530;
      };
      obs-studio.enable = true;
      thunar = {
        enable = true;
        bookmarks = [
          "file://${config.hj.directory}/.local/packages Packages"
          "file://${config.hj.directory}/.local/torrents Torrents"
        ];
      };
      discord.enable = true;
      librewolf.enable = true;
      chromium = {
        enable = true;
        wootility.enable = true;
        scyrox-s-center.enable = true;
      };
      startpage.enable = true;
      fastfetch = {
        enable = true;
        shellIntegration = true;
      };
      git = {
        enable = true;
        name = "fazzi";
        email = "faaris<dot>ansari<at>proton<dot>me";
      };
      zsh.enable = true;
      bottom.enable = true;
      zoxide.enable = true;
      nh.enable = true;
      ncmpcpp.enable = true;
      hyprland = {
        enable = true;
        defaultMonitor = "DP-3";
        secondaryMonitor = "DP-2";
        useGit = true;
        hlConfig = {
          render = {
            async_commit = true;
            direct_scanout = 1;
          };
        };
        extraConfig = # lua
          ''
            hl.monitor({
              output = "desc:GIGA-BYTE TECHNOLOGY CO. LTD. MO27Q28G 25392F000917",
              mode = "highres",
              bitdepth = 10,
              -- ds reverts back to srgb. so instead of wide colour cm in Hyprland,
              -- set the profile in my monitor OSD to srgb. This clamps the colours
              -- to srgb perfectly without Hyprland needing to step in.
              cm = "srgb",
              -- always signal BT2020, avoids a blank when toggling HDR. This
              -- monitor does nothing with the BT2020 flag in SDR, so it's safe.
              supports_wide_color = 2,
              -- Ujin recommended this so it's what i'm using
              sdr_min_luminance = 0.005,
              -- in essence, set the brightness of SDR windows.
              -- 203 is a good value, or 280 if you want it brighter.
              sdr_max_luminance = 203,
            })

            hl.monitor({
              output = "desc:GIGA-BYTE TECHNOLOGY CO. LTD. M27Q 20120B000001",
              mode = "highres",
              supports_hdr = -1, -- hdr sucks on this monitor lol
              supports_wide_color = -1, -- only supports at lower 120Hz
              icc = "${config.hush.secrets.m27q.path}",
              position = "auto-left",
              vrr = 1, -- this monitor doesn't flicker when using VRR at all
            })
          '';
      };
      hyprlock.enable = true;
      wallust.enable = true;
      beer.enable = true;
      fuzzel.enable = true;
    };
  };
}
