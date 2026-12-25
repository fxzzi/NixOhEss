{ config, ... }: {
  cfg = {
    core = {
      isLaptop = true;
      smoothScroll = false;
      keyLayout = "uk";
      networkmanager.enable = true;
    };
    services = {
      ags.enable = true;
      stash.enable = true;
      mullvad.enable = true;
      gcr-ssh-agent.enable = true;
      pipewire.enable = true;
      syncthing.enable = true;
      mpd = {
        enable = true;
        mpris.enable = true;
        notification.enable = true;
      };
      hypridle = {
        enable = true;
        lockTimeout = 360;
        suspendTimeout = 420;
      };
      hyprpaper.enable = true;
      hyprsunset.enable = true;
      xdph.enable = true;
      dunst.enable = true;
      greetd.enable = true;
      printing.enable = true;
    };
    hardware = {
      scanning.enable = true;
      amdgpu.enable = true;
    };
    programs = {
      codium.enable = true;
      # mangohud.enable = true;
      steam.enable = true;
      nvf.enable = true;
      adb.enable = true;
      wallust.enable = true;
      beer.enable = true;
      fuzzel.enable = true;
      mpv.enable = true;
      thunar = {
        enable = true;
        bookmarks = [ "file://${config.hj.directory}/.local/packages Packages" ];
      };
      discord = {
        enable = true;
        minimizeToTray = false;
      };
      librewolf = {
        enable = true;
      };
      chromium = {
        enable = true;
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
        defaultMonitor = "eDP-1";
        # useGit = true;
        hlConfig = {
          # tearing is useful at 60hz and without VRR
          general.allow_tearing = 1;
          misc.vrr = 0;
          render = {
            # sidestep all cm issues by just disabling it
            cm_enabled = 0;
          };
        };
      };
      hyprlock.enable = true;
    };
  };
}
