{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkIf
    concatStringsSep
    optionals
    ;
  cfg = config.cfg.programs.discord;

  disableFeatures = [
    # stop allowing chromium / electron to adjust your mic gain
    "WebRtcAllowInputVolumeAdjustment"
  ];
  enableFeatures = [
    # vaapi info: https://chromium.googlesource.com/chromium/src/+/refs/heads/main/docs/gpu/vaapi.md
    "AcceleratedVideoDecodeLinuxGL"
    "AcceleratedVideoDecodeLinuxZeroCopyGL"
    "AcceleratedVideoEncoder"
    "VaapiOnNvidiaGPUs"
    "WaylandLinuxDrmSyncobj" # fix flickering on nvidia
    "MiddleClickAutoscroll"
  ];

  commandLineArgs = [
    # hdr, wcg
    "--enable-experimental-web-platform-features"

    "--enable-features=${concatStringsSep "," enableFeatures}"
    "--disable-features=${concatStringsSep "," disableFeatures}"
  ]
  ++ optionals (!config.cfg.core.smoothScroll) [
    "--disable-smooth-scrolling"
  ]
  ++ optionals config.cfg.hardware.nvidia.enable [
    # vulkan-vaapi-driver cannot load in the gpu sandbox
    "--disable-gpu-sandbox"
  ];

  # Use the below variables to create a list of fonts which can
  # be used in openasar quickcss.

  # It works by parsing the list of fonts from fontconfig and
  # wrapping them in quotes and separating them with commas.
  # for some reason, I couldn't just use `sans-serif` and `monospace`
  # as it wouldn't render correctly, i.e. no bold text, text was squished.
  # Explicity listing the fonts however seems to have worked.
  font = config.fonts.fontconfig.defaultFonts;
  wrapFonts = fonts: concatStringsSep ", " fonts;

  primaryFont = wrapFonts (font.sansSerif ++ font.emoji);
  monoFont = wrapFonts (font.monospace ++ font.emoji);

  css =
    # this css is made for discord compact mode. if you're not using that, stuff won't align!!
    # css
    ''
      /* Hide nitro begging */
      ${builtins.readFile "${inputs.disblock-origin}/DisblockOrigin.theme.css"}

      /* Hide the Visual Refresh title bar */
      .visual-refresh {
        /* Hide the bar itself */
        --custom-app-top-bar-height: 0px !important;

        /* Title bar buttons are still visible so hide them too */
        div.base_pog62O > div.bar_3zSH5d {
          display: none;
        }

        /* Bring the server list down a few pixels */
        [data-list-id="guildsnav"] > .scroller_5dqHTG {
          margin-top: 8px;
        }
      }

      :root {
        /* Use system fonts for UI */
        --font-primary: ${primaryFont} !important;
        --font-display: ${primaryFont} !important;
        --font-headline: ${primaryFont} !important;
        --font-code: ${monoFont} !important;

        /* Disblock settings */
        --display-clan-tags: none;
        --display-active-now: none;
        --display-hover-reaction-emoji: none;
        --display-voice-status: none;
        --bool-show-name-gradients: false;
      }

      /* Make "Read All" vencord button text smaller */
      button.vc-ranb-button {
        font-size: 9.5pt;
        font-weight: normal;
      }

      /* Hide Discover button */
      div[data-list-item-id="guildsnav___guild-discover-button"] {
        display: none !important;
      }

      /* Hide voice settings menus in user panel */
      div[class^="audioButtonParent__"] button[role="switch"] {
        border-radius: var(--radius-sm);
        & ~ button { display: none; }
      }
      /* Also reduce the gap between the buttons */
      div.container_g6VwXp > div.buttons_g6VwXp {
        gap: 1px;
      }
    '';
in
{
  options.cfg.programs.discord = {
    enable = mkEnableOption "discord";
    minimizeToTray = mkEnableOption "Minimize to tray" // {
      default = true;
    };
  };

  config = mkIf cfg.enable {
    hj = {
      xdg.config.files = {
        "discord/settings.json" = {
          generator = lib.generators.toJSON { };
          value = {
            SKIP_HOST_UPDATE = true;
            SKIP_MODULE_UPDATE = true;
            USE_NEW_UPDATER = false;

            # access to inspect element
            DANGEROUS_ENABLE_DEVTOOLS_ONLY_ENABLE_IF_YOU_KNOW_WHAT_YOURE_DOING = true;

            MINIMIZE_TO_TRAY = cfg.minimizeToTray;
            OPEN_ON_STARTUP = false;
            BACKGROUND_COLOR = "#121214";

            enableHardwareAcceleration = true;
            openH264Enabled = true;

            # no idea what these do, but they're there by default.
            offloadAdmControls = true;
            chromiumSwitches = { };

            openasar = {
              # don't show the OA setup wizard on launch
              setup = true;
              # using the performance preset breaks vaapi
              cmdPreset = "balanced";
              # quickstart is buggy and breaks discord sometimes.
              quickstart = false;
            };
          };
        };
        "Equicord/settings/quickCss.css".text = css;
      };
      packages = [
        (pkgs.callPackage "${inputs.nixcord}/pkgs/discord" {
          inherit commandLineArgs;
          withTTS = false;
          withOpenASAR = true;
          withEquicord = true;
          equicord = pkgs.callPackage "${inputs.nixcord}/pkgs/equicord" { };
        })
      ];
    };
  };
}
