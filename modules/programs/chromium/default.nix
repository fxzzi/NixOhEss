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
    optionals
    optionalAttrs
    concatStringsSep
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

  commandLineArgs = [
    # hdr, wcg
    "--enable-experimental-web-platform-features"
    # allow installing ungoogled-chromium webstore stuff
    "--extension-mime-request-handling=always-prompt-for-install"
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

  wootility = pkgs.makeDesktopItem {
    name = "wootility";
    desktopName = "Wootility Web";
    exec = "chromium --app=https://beta.wootility.io/ %U";
    terminal = false;
    icon = ./icons/wootility-web.svg;
  };
  scyrox-s-center = pkgs.makeDesktopItem {
    name = "scyrox-s-center";
    desktopName = "Scyrox S-center";
    exec = "chromium --app=https://www.scyrox.net/ %U";
    terminal = false;
    icon = ./icons/scyrox-s-center.svg;
  };
  mchose-m-hub = pkgs.makeDesktopItem {
    name = "mchose-m-hub";
    desktopName = "MCHOSE M HUB";
    exec = "chromium --app=https://www.mchose.com.cn/ %U";
    terminal = false;
    icon = ./icons/mchose-m-hub.svg;
  };
  via = pkgs.makeDesktopItem {
    name = "via";
    desktopName = "VIA";
    exec = "chromium --app=https://usevia.app/ %U";
    terminal = false;
    icon = ./icons/via.svg;
  };
in
{
  options.cfg.programs.chromium = {
    enable = mkEnableOption "chromium";
    wootility.enable = mkEnableOption "wootility";
    scyrox-s-center.enable = mkEnableOption "scyrox-s-center";
    mchose-m-hub.enable = mkEnableOption "mchose-m-hub";
    via.enable = mkEnableOption "via";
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
        inherit commandLineArgs;
      })
      (mkIf cfg.wootility.enable wootility)
      (mkIf cfg.scyrox-s-center.enable scyrox-s-center)
      (mkIf cfg.mchose-m-hub.enable mchose-m-hub)
      (mkIf cfg.via.enable via)
    ];

  };
}
