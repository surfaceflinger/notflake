{
  den.aspects.nat.provides.desktop.homeManager = { lib, ... }: {
    programs.vesktop.vencord.settings.plugins =
      lib.mapAttrs (_: settings: { enabled = true; } // settings)
        {
          AccountPanelServerProfile = { };
          AlwaysTrust = { };
          AnonymiseFileNames = {
            method = 0;
            randomisedLength = 16;
          };
          BadgeAPI = { };
          BetterGifAltText = { };
          BetterSessions = {
            backgroundCheck = true;
            checkInterval = 22;
          };
          BetterSettings = { };
          BetterUploadButton = { };
          BetterYouTubeEmbeds = { };
          BiggerStreamPreview = { };
          CallTimer.format = "stopwatch";
          ChatInputButtonAPI = { };
          ClearURLs = { };
          CommandsAPI = { };
          ConcatenatedComponentExtractor = { };
          ConsoleJanitor = {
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
          ContextMenuAPI = { };
          CopyEmojiMarkdown = { };
          CopyFileContents = { };
          CopyUserURLs = { };
          CrashHandler.attemptToNavigateToHome = true;
          Dearrow.replaceElements = 1;
          DisableCallIdle = { };
          DisableDeepLinks = { };
          DynamicImageModalAPI = { };
          FakeNitro = {
            enableEmojiBypass = false;
            transformEmojis = false;
            enableStickerBypass = false;
            transformStickers = false;
            useHyperLinks = false;
          };
          FavoriteGifSearch.searchOption = "hostandpath";
          FixCodeblockGap = { };
          FixDiscordCss = { };
          FixImagesQuality = { };
          FixSpotifyEmbeds = { };
          FixYoutubeEmbeds = { };
          ForceOwnerCrown = { };
          FriendsSince = { };
          FullSearchContext = { };
          GameActivityToggle = {
            oldIcon = true;
            location = "PANEL";
          };
          GifPaste = { };
          ImageZoom = {
            saveZoomValues = false;
            nearestNeighbour = true;
          };
          iLoveSpam = { };
          KeepCurrentChannel = { };
          MemberCount = { };
          MemberListDecoratorsAPI = { };
          MessageAccessoriesAPI = { };
          MessageDecorationsAPI = { };
          MessageEventsAPI = { };
          MessageLinkEmbeds = {
            automodEmbeds = "never";
            listMode = "blacklist";
            messageBackgroundColor = true;
          };
          MessageLogger = {
            ignoreBots = false;
            ignoreSelf = true;
          };
          MessagePopoverAPI = { };
          MessageUpdaterAPI = { };
          MutualGroupDMs = { };
          NewGuildSettings.messages = 3;
          NoBlockedMessages = { };
          NoDevtoolsWarning = { };
          NoF1 = { };
          NoOnboardingDelay = { };
          NormalizeMessageLinks = { };
          NoScreensharePreview = { };
          NoticesAPI = { };
          NoTrack.allowBadgeTracking = true;
          NoUnblockToJump = { };
          NSFWGateBypass = { };
          OnePingPerDM = {
            channelToAffect = "both_dms";
            allowMentions = true;
            allowEveryone = true;
          };
          OpenInApp = {
            spotify = true;
            steam = true;
            epic = true;
            tidal = true;
            itunes = true;
          };
          PermissionsViewer = {
            permissionsSortOrder = 0;
            defaultPermissionsDropdownState = false;
          };
          PictureInPicture.loop = false;
          ReactErrorDecoder = { };
          ReadAllNotificationsButton = { };
          RelationshipNotifier = {
            notices = true;
            offlineRemovals = true;
            friends = true;
            friendRequestCancels = true;
            servers = true;
            groups = true;
          };
          ReplaceGoogleSearch = {
            customEngineName = "Kagi";
            customEngineURL = "https://kagi.com/search?q=";
          };
          RevealAllSpoilers = { };
          ReverseImageSearch = { };
          ReviewDB = {
            notifyReviews = true;
            showWarning = true;
            hideTimestamps = false;
            hideBlockedUsers = false;
          };
          SecretRingToneEnabler.onlySnow = true;
          ServerInfo = { };
          ServerListAPI = { };
          Settings.settingsLocation = "aboveActivity";
          ShowHiddenThings = {
            showTimeouts = true;
            showInvitesPaused = true;
            showModView = true;
          };
          ShowMeYourName = {
            mode = "user";
            inReplies = true;
            friendNicknames = "dms";
          };
          SilentTyping.contextMenu = false;
          SortFriendRequests.showDates = true;
          StreamerModeOnStream = { };
          Summaries.summaryExpiryThresholdDays = 3;
          SupportHelper = { };
          ThemeAttributes = { };
          TypingIndicator.indicatorMode = 1;
          TypingTweaks.showAvatars = false;
          Unindent = { };
          UnlockedAvatarZoom = { };
          UnsuppressEmbeds = { };
          UserSettingsAPI = { };
          UserVoiceShow.showVoiceChannelSectionHeader = true;
          ValidReply = { };
          ValidUser = { };
          VesktopPatches = { };
          ViewIcons = {
            format = "png";
            imgSize = "4096";
          };
          VoiceChatDoubleClick = { };
          VoiceDownload = { };
          WebContextMenus.addBack = true;
          WebScreenShareFixes.betterCodecs = true;
          YoutubeAdblock = { };
        };
  };
}
