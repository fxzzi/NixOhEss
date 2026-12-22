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
            # udm14 parameter requests Google to return a more stripped down view for search
            # results, omitting much of the additional junk inserted by allegedly AI processes.
            URLTemplate = "https://www.google.com/search?q={searchTerms}&udm=14";
            Method = "GET";
            IconURL = "https://www.google.com/favicon.ico";
            Alias = "@g";
            Description = "Google Search";
            SuggestURLTemplate = "https://suggestqueries.google.com/complete/search?client=firefox&q={searchTerms}";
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
    # librewolf re-enabled the sandbox recently, which broke my new tab override setup.
    # this jank solution below is able to re-disable it again. maybe don't do this???
    nixpkgs.overlays = [
      (_: prev: {
        librewolf-bin-unwrapped = prev.librewolf-bin-unwrapped.overrideAttrs (old: {
          postInstall = (old.postInstall or "") + ''
            echo 'pref("general.config.sandbox_enabled", false);' \
              >> "$out/lib/librewolf-bin-${prev.librewolf-bin-unwrapped.version}/defaults/pref/local-settings.js"
          '';
        });
      })
    ];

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
