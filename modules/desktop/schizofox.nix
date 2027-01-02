{ inputs, ... }: {
  den.aspects.desktop.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      c = config.lib.stylix.colors;
    in
    {
      imports = [ inputs.schizofox.homeManagerModules.default ];

      home.sessionVariables.BROWSER = "schizofox";

      programs.schizofox = {
        enable = true;
        package =
          let
            unwrapped =
              inputs.flake-firefox-nightly.packages.${pkgs.stdenv.hostPlatform.system}.firefox-esr-bin.unwrapped;
          in
          pkgs.symlinkJoin {
            inherit (unwrapped)
              name
              pname
              version
              passthru
              meta
              ;
            paths = [ unwrapped ];
            # schizofox hardcodes $out/bin/firefox while firefox-esr-bin only ships bin/firefox-esr
            postBuild = "ln -s firefox-esr $out/bin/firefox";
          };

        security = {
          sandbox.enable = false;
          webGPU.enable = true;
          maxTabsUndo = 0;
        };

        wrapperArgs = {
          # schizofox hardcodes $out/bin/firefox while firefox-esr-bin sets binaryName = "firefox-esr"
          applicationName = "firefox";
          extraPolicies = {
            PromptForDownloadLocation = false;
            # the boolean policy would also clear cookies and site storage
            SanitizeOnShutdown = {
              # clearing history on shutdown wipes sessionstore (open and pinned tabs)
              History = false;
              FormData = true;
              SiteSettings = false;
            };
          };
        };

        settings = {
          # disable history recording instead of clearing it on shutdown
          "places.history.enabled" = false;

          "browser.uidensity" = 1;
          "dom.event.clipboardevents.enabled" = true;

          "browser.search.context.loadInBackground" = true;
          "browser.tabs.groups.enabled" = false;
          "browser.tabs.loadBookmarksInBackground" = true;
          "browser.tabs.loadDivertedInBackground" = false;
          "browser.tabs.loadInBackground" = true;
          "toolkit.tabbox.switchByScrolling" = true;

          "browser.newtabpage.activity-stream.logowordmark.alwaysVisible" = false;
          "browser.urlbar.scotchBonnet.enableOverride" = false;
          "svg.context-properties.content.enabled" = true;
          "widget.gtk.rounded-bottom-corners.enabled" = false;
        };

        extensions = {
          enableExtraExtensions = true;
          extraExtensions =
            {
              "{1be309c5-3e4f-4b99-927d-bb500eb4fa88}" = "augmented-steam";
              "{446900e4-71c2-419f-a6a7-df9c091e268b}" = "bitwarden-password-manager";
              "7esoorv3@alefvanoon.anonaddy.me" = "libredirect";
              "{a4c4eda4-fb84-4a84-b4a1-f7c1cbf2a1ad}" = "refined-github-";
              "{aecec67f-0d10-4fa7-b7c7-609a2db280cf}" = "violentmonkey";
              "{b5501fd1-7084-45c5-9aa6-567c2fcf5dc6}" = "ruffle_rs";
              "{cb31ec5d-c49a-4e5a-b240-16c767444f62}" = "indie-wiki-buddy";
              "cliget@zaidabdulla.com" = "cliget";
              "deArrow@ajay.app" = "dearrow";
              "search@kagi.com" = "kagi-search-for-firefox";
              "sponsorBlocker@ajay.app" = "sponsorblock";
              "uBlock0@raymondhill.net" = "ublock-origin";
            }
            |> lib.mapAttrs (
              _: slug: { install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi"; }
            );
        };

        misc = {
          contextMenu.enable = true;
          disableWebgl = false;
          displayBookmarksInToolbar = "always";
          drm.enable = true;
          firefoxSync = true;
        };

        search = {
          defaultSearchEngine = "Kagi";
          addEngines = [
            {
              Name = "Kagi";
              Description = "Search";
              Alias = "!kagi";
              Method = "GET";
              URLTemplate = "https://kagi.com/search?q={searchTerms}";
            }
            {
              Name = "Googol";
              Description = "Not worth using anymore tbh";
              Alias = "!goog";
              Method = "GET";
              URLTemplate = "https://google.com/search?q={searchTerms}";
            }
            {
              Name = "Parcels";
              Description = "drugs tracking";
              Alias = "!track";
              Method = "GET";
              URLTemplate = "https://parcelsapp.com/en/tracking/{searchTerms}";
            }
            {
              Name = "EXT Torrents";
              Description = "torrents yeah";
              Alias = "!torrent";
              Method = "GET";
              URLTemplate = "https://ext.to/browse/?q={searchTerms}";
            }
          ];
        };

        theme = {
          font = config.stylix.fonts.sansSerif.name;
          colors = {
            background = c.base00;
            background-darker = c.base01;
            foreground = c.base05;
            primary = c.base0D;
            border = c.base02;
          };
        };
      };
    };
}
