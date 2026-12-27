{
  pkgs,
  config,
  lib,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkIf
    mapAttrs
    optionalAttrs
    ;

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
      DNSOverHTTPS = {
        Enabled = true;
        ProviderURL = "https://cloudflare-dns.com/dns-query";
        Fallback = true; # allow falling back to system DNS
        Locked = true;
      };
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
    }
    // optionalAttrs config.cfg.programs.startpage.enable {
      Homepage = {
        URL = config.cfg.programs.startpage.page;
        Locked = true;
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
