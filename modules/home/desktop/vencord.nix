_: {
  programs.vesktop = {
    enable = true;

    settings = {
      disableMinSize = true;
      disableSmoothScroll = true;
      enableSplashScreen = false;
      hardwareVideoAcceleration = true;
      hardwareVideoEncoding = true;
      minimizeToTray = false;
      nativeTitleBar = true;
      tray = false;
      webRTCIPHandlingPolicy = "default_public_and_private_interfaces";
    };

    vencord = {
      settings = {
        autoUpdateNotification = false;
        themeLinks = [
          "https://codeberg.org/AllPurposeMat/Disblock-Origin/raw/branch/master/DisblockOrigin.theme.css"
        ];
        plugins = {
          AccountPanelServerProfile.enabled = true;
          AlwaysTrust.enabled = true;
          BadgeAPI.enabled = true;
          BetterGifAltText.enabled = true;
          BetterSettings.enabled = true;
          BetterUploadButton.enabled = true;
          BetterYouTubeEmbeds.enabled = true;
          BiggerStreamPreview.enabled = true;
          ChatInputButtonAPI.enabled = true;
          ClearURLs.enabled = true;
          CommandsAPI.enabled = true;
          ConcatenatedComponentExtractor.enabled = true;
          ContextMenuAPI.enabled = true;
          CopyEmojiMarkdown.enabled = true;
          CopyFileContents.enabled = true;
          CopyUserURLs.enabled = true;
          DisableCallIdle.enabled = true;
          DisableDeepLinks.enabled = true;
          DynamicImageModalAPI.enabled = true;
          FixCodeblockGap.enabled = true;
          FixDiscordCss.enabled = true;
          FixImagesQuality.enabled = true;
          FixSpotifyEmbeds.enabled = true;
          FixYoutubeEmbeds.enabled = true;
          ForceOwnerCrown.enabled = true;
          FriendsSince.enabled = true;
          FullSearchContext.enabled = true;
          GifPaste.enabled = true;
          iLoveSpam.enabled = true;
          KeepCurrentChannel.enabled = true;
          MemberCount.enabled = true;
          MemberListDecoratorsAPI.enabled = true;
          MessageAccessoriesAPI.enabled = true;
          MessageDecorationsAPI.enabled = true;
          MessageEventsAPI.enabled = true;
          MessagePopoverAPI.enabled = true;
          MessageUpdaterAPI.enabled = true;
          MutualGroupDMs.enabled = true;
          NoBlockedMessages.enabled = true;
          NoDevtoolsWarning.enabled = true;
          NoF1.enabled = true;
          NoOnboardingDelay.enabled = true;
          NormalizeMessageLinks.enabled = true;
          NoScreensharePreview.enabled = true;
          NoticesAPI.enabled = true;
          NoUnblockToJump.enabled = true;
          NSFWGateBypass.enabled = true;
          ReactErrorDecoder.enabled = true;
          ReadAllNotificationsButton.enabled = true;
          RevealAllSpoilers.enabled = true;
          ReverseImageSearch.enabled = true;
          ServerInfo.enabled = true;
          ServerListAPI.enabled = true;
          StreamerModeOnStream.enabled = true;
          SupportHelper.enabled = true;
          ThemeAttributes.enabled = true;
          Unindent.enabled = true;
          UnlockedAvatarZoom.enabled = true;
          UnsuppressEmbeds.enabled = true;
          UserSettingsAPI.enabled = true;
          ValidReply.enabled = true;
          ValidUser.enabled = true;
          VesktopPatches.enabled = true;
          VoiceChatDoubleClick.enabled = true;
          VoiceDownload.enabled = true;
          YoutubeAdblock.enabled = true;
          AnonymiseFileNames = {
            enabled = true;
            method = 0;
            randomisedLength = 16;
          };
          BetterSessions = {
            enabled = true;
            backgroundCheck = true;
            checkInterval = 22;
          };
          CallTimer = {
            enabled = true;
            format = "stopwatch";
          };
          ConsoleJanitor = {
            enabled = true;
            disableNoisyLoggers = false;
            allowLevel = {
              error = true;
              warn = false;
              trace = false;
              log = false;
              info = false;
              debug = false;
            };
          };
          CrashHandler = {
            enabled = true;
            attemptToNavigateToHome = true;
          };
          Dearrow = {
            enabled = true;
            replaceElements = 1;
          };
          FakeNitro = {
            enabled = true;
            enableEmojiBypass = false;
            transformEmojis = false;
            enableStickerBypass = false;
            transformStickers = false;
            useHyperLinks = false;
          };
          FavoriteGifSearch = {
            enabled = true;
            searchOption = "hostandpath";
          };
          GameActivityToggle = {
            enabled = true;
            oldIcon = true;
            location = "PANEL";
          };
          ImageZoom = {
            enabled = true;
            saveZoomValues = false;
            nearestNeighbour = true;
          };
          MessageLinkEmbeds = {
            enabled = true;
            automodEmbeds = "never";
            listMode = "blacklist";
            messageBackgroundColor = true;
          };
          MessageLogger = {
            enabled = true;
            ignoreBots = false;
            ignoreSelf = true;
          };
          NewGuildSettings = {
            enabled = true;
            messages = 3;
          };
          NoTrack = {
            enabled = true;
            allowBadgeTracking = true;
          };
          OnePingPerDM = {
            enabled = true;
            channelToAffect = "both_dms";
            allowMentions = true;
            allowEveryone = true;
          };
          OpenInApp = {
            enabled = true;
            spotify = true;
            steam = true;
            epic = true;
            tidal = true;
            itunes = true;
          };
          PermissionsViewer = {
            enabled = true;
            permissionsSortOrder = 0;
            defaultPermissionsDropdownState = false;
          };
          PictureInPicture = {
            enabled = true;
            loop = false;
          };
          RelationshipNotifier = {
            enabled = true;
            notices = true;
            offlineRemovals = true;
            friends = true;
            friendRequestCancels = true;
            servers = true;
            groups = true;
          };
          ReplaceGoogleSearch = {
            enabled = true;
            customEngineName = "Kagi";
            customEngineURL = "https://kagi.com/search?q=";
          };
          ReviewDB = {
            enabled = true;
            notifyReviews = true;
            showWarning = true;
            hideTimestamps = false;
            hideBlockedUsers = false;
          };
          SecretRingToneEnabler = {
            enabled = true;
            onlySnow = true;
          };
          Settings = {
            enabled = true;
            settingsLocation = "aboveActivity";
          };
          ShowHiddenThings = {
            enabled = true;
            showTimeouts = true;
            showInvitesPaused = true;
            showModView = true;
          };
          ShowMeYourName = {
            enabled = true;
            mode = "user";
            inReplies = true;
            friendNicknames = "dms";
          };
          SilentTyping = {
            enabled = true;
            contextMenu = false;
          };
          SortFriendRequests = {
            enabled = true;
            showDates = true;
          };
          Summaries = {
            enabled = true;
            summaryExpiryThresholdDays = 3;
          };
          TypingIndicator = {
            enabled = true;
            indicatorMode = 1;
          };
          TypingTweaks = {
            enabled = true;
            showAvatars = false;
          };
          UserVoiceShow = {
            enabled = true;
            showVoiceChannelSectionHeader = true;
          };
          ViewIcons = {
            enabled = true;
            format = "png";
            imgSize = "4096";
          };
          WebContextMenus = {
            enabled = true;
            addBack = true;
          };
          WebScreenShareFixes = {
            enabled = true;
            betterCodecs = true;
          };
        };
      };

      extraQuickCss = ''
        :root {
          --display-gif-button: unset;
          --display-hover-reaction-emoji: none;
          --display-super-reactions: none;
          --display-active-now: none;
          --display-clan-tags: none;
          --bool-show-name-gradients: false;
          --display-server-members-activity: none;
          --display-settings-billing-header: none;
          --display-settings-gift-inventory-tab: none;
          --font-primary: "Atkinson Hyperlegible Next" !important;
          --font-display: "Atkinson Hyperlegible Next" !important;
          --font-headline: "Atkinson Hyperlegible Next" !important;
          --font-code: "Cascadia Mono PL" !important;
        }

        body {
          zoom: 1.07;
        }
      '';
    };
  };
}
