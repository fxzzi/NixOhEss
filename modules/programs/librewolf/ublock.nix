{ lib, ... }:
let
  inherit (lib)
    mkOption
    types
    splitString
    removeSuffix
    ;
in
{
  # internal option so we can apply this policy in the other file
  options.cfg.programs.librewolf.ublock = mkOption {
    type = types.attrs;
    internal = true;
  };

  # https://github.com/gorhill/uBlock/wiki/Deploying-uBlock-Origin:-configuration
  # note: toOverwrite replaces local state on every launch, so dashboard edits won't stick.
  config.cfg.programs.librewolf.ublock = {
    userSettings = [
      [
        "advancedUserEnabled"
        "true"
      ]
      [
        "cloudStorageEnabled"
        "true"
      ]
      [
        "popupPanelSections"
        "15"
      ]
      # needed for the trusted-replace-argument filters below
      [
        "userFiltersTrusted"
        "true"
      ]
    ];
    toOverwrite = {
      filterLists = [
        "user-filters"
        "ublock-filters"
        "ublock-badware"
        "ublock-privacy"
        "ublock-quick-fixes"
        "ublock-unbreak"
        "ublock-experimental"
        "easylist"
        "easyprivacy"
        "LegitimateURLShortener"
        "adguard-spyware-url"
        "urlhaus-1"
        "curben-phishing"
        "plowe-0"
        "fanboy-cookiemonster"
        "ublock-cookies-easylist"
        "fanboy-ai-suggestions"
        "easylist-chat"
        "easylist-newsletters"
        "easylist-notifications"
        "easylist-annoyances"
        "ublock-annoyances"
        # custom filter lists
        "https://raw.githubusercontent.com/yokoffing/filterlists/main/block_third_party_fonts.txt"
        "https://raw.githubusercontent.com/Stevoisiak/Stevos-AI-Blocklist/refs/heads/main/GenAI-Blocklist.txt"
      ];
      trustedSiteDirectives = [
        "chrome-extension-scheme"
        "file-scheme"
        "moz-extension-scheme"
        "fazzi.co.uk"
      ];
      filters = splitString "\n" (
        removeSuffix "\n" ''
          ! Fix random / inconsistent gaps on youtube home
          www.youtube.com###contents.ytd-rich-grid-renderer > :not(ytd-rich-item-renderer, ytd-continuation-item-renderer)
          www.youtube.com##ytd-rich-item-renderer[is-in-first-column]:style(margin-left: calc(var(--ytd-rich-grid-item-margin)/2) !important)
          www.youtube.com##ytd-ghost-grid-renderer

          ! 5 videos per row on home page
          www.youtube.com##ytd-rich-grid-renderer:style(--ytd-rich-grid-items-per-row: 5 !important;)

          ! YT Homepage and Subscriptions (Grid View) - Hide the Shorts section
          youtube.com##[is-shorts]
          ! YT Menu - Hide the Shorts button
          www.youtube.com###guide [title="Shorts"], .ytd-mini-guide-entry-renderer[title="Shorts"]
          ! YT Search - Hide Shorts
          www.youtube.com##ytd-search ytd-video-renderer:has([overlay-style="SHORTS"])
          ! YT Search, Channels, Subscriptions (List View) and Sidebar/Below Player Recommendations - Hide the Shorts sections
          www.youtube.com##ytd-reel-shelf-renderer
          ! YT Channels - Hide the Shorts tab
          www.youtube.com##[tab-title="Shorts"]
          ! YT Subscriptions - Hide Shorts - Grid View
          www.youtube.com##ytd-browse[page-subtype="subscriptions"] ytd-grid-video-renderer:has([overlay-style="SHORTS"])
          ! YT Subscriptions - Hide Shorts - List View
          www.youtube.com##ytd-browse[page-subtype="subscriptions"] ytd-video-renderer:has([overlay-style="SHORTS"])
          ! YT Subscriptions - New Layout - Hide Shorts
          www.youtube.com##ytd-browse[page-subtype="subscriptions"] ytd-rich-item-renderer:has([overlay-style="SHORTS"])
          ! YT Sidebar - Hide Shorts
          www.youtube.com###related ytd-compact-video-renderer:has([overlay-style="SHORTS"])

          ! YT Homepage - Hide the Posts Section
          www.youtube.com##ytd-browse[page-subtype="home"] ytd-rich-section-renderer:has(ytd-rich-item-renderer[is-post])
          ! YT Homepage - Hide Posts
          www.youtube.com##ytd-browse[page-subtype="home"] ytd-rich-item-renderer[is-post]

          ! Brand image in the corner of videos
          youtube.com##.ytp-button.branding-img-container

          ! Hide the "Thanks" button under videos
          www.youtube.com##[aria-label="Thanks"]:upward(yt-button-view-model)
          ! Also the "Clip" button
          www.youtube.com##[aria-label="Clip"]:upward(yt-button-view-model)

          ! hide "Search with your voice" button (YouTube users have no voice)
          www.youtube.com###masthead #center #voice-search-button

          ! hide "+Create" button
          www.youtube.com###masthead #end #buttons > ytd-button-renderer

          ! hide "Explore" menu section
          www.youtube.com##ytd-guide-section-renderer:has(#guide-section-title:has-text(/Explore/))

          ! hide "More from YouTube" menu section
          www.youtube.com##ytd-guide-section-renderer:has(#guide-section-title:has-text(/More from YouTube/))

          ! hide "1080p Premium HD" (which is nothing more than an ad for premium) in video quality settings menu
          www.youtube.com##.ytp-quality-menu .ytp-menuitem:has(.ytp-premium-label)

          ! hide the "Experiencing interruptions?" toast message because of AdBlock
          www.youtube.com##.snackbarViewModelEngagementBarWrapper:has-text(/Experiencing interruptions\?/i)

          ! hide the like dislike comment box in fs
          www.youtube.com##.html5-video-player .ytp-overlay-bottom-right

          ! old youtube player ui
          www.youtube.com##+js(set, yt.config_.EXPERIMENT_FLAGS.delhi_modern_web_player, false)
          www.youtube.com##+js(set, yt.config_.EXPERIMENT_FLAGS.delhi_modern_web_player_icons, false)

          www.youtube.com##+js(trusted-replace-argument, String.prototype.split, this, repl:/&delhi_modern_web_player=true//, condition, H5_async_logging_delay_ms=)
          www.youtube.com##+js(trusted-replace-argument, String.prototype.split, this, repl:/&delhi_modern_web_player_icons=true//, condition, H5_async_logging_delay_ms=)

          ! larger text size for timestamp and chapters
          youtube.com##.html5-video-player .ytp-left-controls:style(font-size: 120% !important;)
          ! larger volume icon
          youtube.com##.html5-video-player .ytp-volume-icon:style(transform: scale(1.2) !important; display: flex !important;)

          ! convert shorts to regular player
          ||youtube.com/shorts/*$uritransform=/shorts\/(.*)/watch?v=\$1/

          ! remove radio in url
          ||youtube.com/watch*&start_radio$doc,removeparam=~v

          ! block the join button for yt memberships
          www.youtube.com###sponsor-button

          ! make the video thumbnails in the sidebar smaller again
          www.youtube.com##+js(set, yt.config_.EXPERIMENT_FLAGS.kevlar_watch_secondary_max_width, 410)
          www.youtube.com###related a:is(.yt-lockup-view-model__content-image,.ytLockupViewModelContentImage), #related ytd-thumbnail:style( width: 170px !important; )

          ! revert the stupid ass side rail
          youtube.com##+js(set, yt.config_.EXPERIMENT_FLAGS.web_side_rail_hide_below_player_description, false)
          youtube.com##+js(set, yt.config_.EXPERIMENT_FLAGS.web_side_rail_hide_live_chat_teaser, false)
          youtube.com##+js(set, yt.config_.EXPERIMENT_FLAGS.web_side_rail_hide_youchat_action_button, false)
          youtube.com##+js(set, yt.config_.EXPERIMENT_FLAGS.web_side_rail_number_shortcuts, false)
          youtube.com##+js(set, yt.config_.EXPERIMENT_FLAGS.web_side_rail_persistent_panels, false)
          youtube.com##+js(set, yt.config_.EXPERIMENT_FLAGS.web_side_rail_with_border, false)
          youtube.com##+js(set, yt.config_.EXPERIMENT_FLAGS.web_enable_sd_ep_open_on_title_click, false)
          youtube.com##+js(set, yt.config_.EXPERIMENT_FLAGS.web_enable_top_right_watch_metadata, false)
          youtube.com##.ytSideRailViewModelHost 
          ! Might not do anything 
          youtube.com##+js(set, yt.config_.EXPERIMENT_FLAGS.enable_web_side_rail, false)
          youtube.com##+js(set, yt.config_.EXPERIMENT_FLAGS.web_stamp_ai_summary_in_sd, false)
          youtube.com##+js(set, yt.config_.EXPERIMENT_FLAGS.web_enable_single_line_title_metadata, false)
          youtube.com##+js(set, yt.config_.EXPERIMENT_FLAGS.web_comments_leave_behind_opens_panel, false)
        ''
      );
    };
  };
}
