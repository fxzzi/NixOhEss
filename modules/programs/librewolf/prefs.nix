{
  config,
  lib,
  ...
}:
let
  inherit (lib)
    mkOption
    types
    concatMapAttrsStringSep
    optionalString
    ;
  inherit (builtins) toJSON;
  prefs = {
    # Set home page
    "browser.startup.homepage" =
      if config.cfg.programs.startpage.enable then config.cfg.programs.startpage.page else "about:home";

    # don't firefox sync the homepage, stops it overwriting on windows.
    "services.sync.prefs.sync.browser.startup.homepage" = !config.cfg.programs.startpage.enable;

    # Revert some security changes
    # webgl isn't too big of an attack vector nowadays
    "librewolf.webgl.prompt" = false;
    "privacy.resistFingerprinting" = false;
    "privacy.sanitize.sanitizeOnShutdown" = false;
    "browser.cache.disk.enable" = true;

    # Stop weirdness when relaunching browser sometimes
    "browser.sessionstore.resume_from_crash" = false;

    # use vkvideo where available
    "media.hardware-video-decoding-vulkan.enabled" = true;
    "media.hardware-video-decoding-vulkan.direct-export.enabled" = true;
    # FIXME: remove when bundled ffvpx is 9.1
    "media.hardware-video-decoding-vulkan.prefer-system-ffmpeg" = true;

    # Mouse behavior
    "middlemouse.paste" = false;
    "general.autoScroll" = true;

    # Disable touchpad overscroll
    "apz.overscroll.enabled" = false;

    # Smooth scrolling
    "general.smoothScroll" = config.cfg.core.smoothScroll;

    # Enable Firefox accounts
    "identity.fxaccounts.enabled" = true;

    # Use system emoji fonts
    "font.name-list.emoji" = "emoji";
    "gfx.font_rendering.opentype_svg.enabled" = false;

    # Don't process mic audio twice when using rnnoise
    "media.getusermedia.audio.processing.agc.enabled" = !config.cfg.services.pipewire.rnnoise.enable;
    "media.getusermedia.audio.processing.agc2.forced" = !config.cfg.services.pipewire.rnnoise.enable;
    "media.getusermedia.audio.processing.noise.enabled" = !config.cfg.services.pipewire.rnnoise.enable;
    "media.getusermedia.audio.processing.hpf.enabled" = !config.cfg.services.pipewire.rnnoise.enable;

    # Disable speech dispatcher stuff
    "reader.parse-on-load.enabled" = false;
    "media.webspeech.synth.enabled" = false;

    # Disable bookmarks bar
    "browser.toolbars.bookmarks.visibility" = "never";

    # use sans serif over serif
    "font.default.x-western" = "sans-serif";

    # Hide X button (not needed in tiling WMs)
    "browser.tabs.inTitlebar" = 0;

    # enable compact ui
    "browser.compactmode.show" = true;
    "browser.uidensity" = 1;

    # allow theming
    "toolkit.legacyUserProfileCustomizations.stylesheets" = true;

    # by default ff hides "http(s)://" in the URL bar. why??
    "browser.urlbar.trimURLs" = false;

    # enable browser data backups
    "browser.backup.scheduled.enabled" = true;
    "browser.backup.location" = "${config.hj.directory}/Documents/Restore LibreWolf";

    # nova looks like crap
    "browser.nova.enabled" = false;

    # enable webrender-compositor, can help with power usage
    # FIXME: enable unconditionally once hyprland 0.58.0
    "gfx.webrender.compositor.force-enabled" = config.cfg.programs.hyprland.useGit;

    # DNS over HTTPS
    "network.trr.mode" = 2; # 2: allows fallback to system DNS
    "network.trr.uri" = "https://cloudflare-dns.com/dns-query";
    "network.trr.custom_uri" = "https://cloudflare-dns.com/dns-query";
  };
  attrsToLines = f: attrs: concatMapAttrsStringSep "\n" f attrs;
  # lockPref here means the options will show grayed out in ff.
  jsPrefs = attrsToLines (name: value: "lockPref(\"${name}\", ${toJSON value});") prefs;
in
{
  # internal option so we can apply these prefs in the other file
  options.cfg.programs.librewolf.prefs = mkOption {
    type = types.str;
    internal = true;
  };

  config.cfg.programs.librewolf.prefs = ''
    ${jsPrefs}
    ${optionalString config.cfg.programs.startpage.enable ''
      // sets the new tab page to our local newtab.
      // keep this last: if it throws, nothing after it runs.
      ChromeUtils.importESModule("resource:///modules/AboutNewTab.sys.mjs").AboutNewTab.newTabURL = "${config.cfg.programs.startpage.page}";
    ''}
  '';
}
