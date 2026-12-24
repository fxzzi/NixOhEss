{
  pkgs,
  config,
  lib,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf mapAttrs;

  extensions = {
    "uBlock0@raymondhill.net" = "ublock-origin";
    "addon@darkreader.org" = "darkreader";
    "sponsorBlocker@ajay.app" = "sponsorblock";
    "CanvasBlocker@kkapsner.de" = "canvasblocker";
  };

  cfg = config.cfg.programs.librewolf;
  librewolf = pkgs.librewolf-bin.override {
    extraPrefs = cfg.prefs;
    # newtab override in prefs.nix needs an unsandboxed autoconfig
    extraAutoConfig = ''pref("general.config.sandbox_enabled", false);'';
    extraPolicies = {
      "3rdparty".Extensions."uBlock0@raymondhill.net" = cfg.ublock;
      ExtensionSettings = mapAttrs (_: slug: {
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
        installation_mode = "force_installed";
        private_browsing = true;
      }) extensions;
      SearchSuggestEnabled = false;
      SearchEngines = {
        PreventInstalls = true;
        Add = [
          {
            Name = "Google";
            URLTemplate = "https://www.google.com/search?q={searchTerms}";
            Method = "GET";
            IconURL = "https://www.google.com/favicon.ico";
            Alias = "@g";
            Description = "Google Search";
          }
        ];
        Remove = [
          "DuckDuckGo"
          "Wikipedia (en)"
          "Mojeek"
          "Startpage"
        ];
        Default = "Google";
      };
    };
  };
in
{
  options.cfg.programs.librewolf = {
    enable = mkEnableOption "librewolf";
  };
  config = mkIf cfg.enable {
    hj.packages = [ librewolf ];

    # nvidia-vaapi-driver doesn't work inside RDD sandbox
    environment.sessionVariables = mkIf config.cfg.hardware.nvidia.enable {
      MOZ_DISABLE_RDD_SANDBOX = 1;
    };

    xdg.mime.defaultApplications = {
      "application/xhtml+xml" = "librewolf.desktop";
      "text/html" = "librewolf.desktop";
      "text/xml" = "librewolf.desktop";
      "x-scheme-handler/ftp" = "librewolf.desktop";
      "x-scheme-handler/http" = "librewolf.desktop";
      "x-scheme-handler/https" = "librewolf.desktop";
    };
  };
}
