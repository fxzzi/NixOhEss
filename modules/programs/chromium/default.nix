{
  lib,
  pkgs,
  config,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkIf
    mkOption
    optionals
    optionalAttrs
    concatStringsSep
    types
    ;
  cfg = config.cfg.programs.chromium;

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

  webApp =
    name: desktopName: url:
    mkIf cfg.${name}.enable (
      pkgs.makeDesktopItem {
        inherit name desktopName;
        exec = "chromium --app=${url} %U";
        terminal = false;
        icon = ./icons/${name}.svg;
      }
    );
in
{
  options.cfg.programs.chromium = {
    enable = mkEnableOption "ungoogled-chromium";
    wootility.enable = mkEnableOption "the Wootility web app";
    scyrox-s-center.enable = mkEnableOption "the Scyrox S-center web app";
    mchose-m-hub.enable = mkEnableOption "the MCHOSE M HUB web app";
    via.enable = mkEnableOption "the VIA web app";
    # also used by discord and codium
    commonArgs = mkOption {
      type = types.listOf types.str;
      internal = true;
      default = [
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
    };
  };
  config = mkIf cfg.enable {
    programs.chromium = {
      enable = true;
      extraOpts = {
        # hide the --disable-gpu-sandbox warning bar
        CommandLineFlagSecurityWarningsEnabled = false;
        # stop begging to be the default browser dude, you ain't firefox
        DefaultBrowserSettingEnabled = false;
      }
      // optionalAttrs config.cfg.programs.startpage.enable {
        NewTabPageLocation = config.cfg.programs.startpage.page;
      };
    };
    hj.packages = [
      (pkgs.ungoogled-chromium.override {
        commandLineArgs = [
          # hdr, wcg
          "--enable-experimental-web-platform-features"
          # allow installing ungoogled-chromium webstore stuff
          "--extension-mime-request-handling=always-prompt-for-install"
        ]
        ++ cfg.commonArgs;
      })
      (webApp "wootility" "Wootility Web" "https://beta.wootility.io/")
      (webApp "scyrox-s-center" "Scyrox S-center" "https://www.scyrox.net/")
      (webApp "mchose-m-hub" "MCHOSE M HUB" "https://www.mchose.com.cn/")
      (webApp "via" "VIA" "https://usevia.app/")
    ];
  };
}
