{
  den.aspects.desktop.homeManager =
    { config, lib, ... }:
    let
      fonts = config.stylix.fonts;
    in
    {
      programs.vesktop = {
        enable = true;
        mutableSettings = true;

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
          mutableSettings = true;

          settings = {
            autoUpdateNotification = false;
            themeLinks = [
              "https://codeberg.org/AllPurposeMat/Disblock-Origin/raw/branch/master/DisblockOrigin.theme.css"
            ];
            plugins =
              lib.genAttrs
                [
                  "AccountPanelServerProfile"
                  "AlwaysTrust"
                  "BadgeAPI"
                  "BetterGifAltText"
                  "BetterSettings"
                  "BetterUploadButton"
                  "BetterYouTubeEmbeds"
                  "BiggerStreamPreview"
                  "ChatInputButtonAPI"
                  "ClearURLs"
                  "CommandsAPI"
                  "ConcatenatedComponentExtractor"
                  "ContextMenuAPI"
                  "CopyEmojiMarkdown"
                  "CopyFileContents"
                  "CopyUserURLs"
                  "DisableCallIdle"
                  "DisableDeepLinks"
                  "DynamicImageModalAPI"
                  "FixCodeblockGap"
                  "FixDiscordCss"
                  "FixImagesQuality"
                  "FixSpotifyEmbeds"
                  "FixYoutubeEmbeds"
                  "ForceOwnerCrown"
                  "FriendsSince"
                  "FullSearchContext"
                  "GifPaste"
                  "iLoveSpam"
                  "KeepCurrentChannel"
                  "MemberCount"
                  "MemberListDecoratorsAPI"
                  "MessageAccessoriesAPI"
                  "MessageDecorationsAPI"
                  "MessageEventsAPI"
                  "MessagePopoverAPI"
                  "MessageUpdaterAPI"
                  "MutualGroupDMs"
                  "NoBlockedMessages"
                  "NoDevtoolsWarning"
                  "NoF1"
                  "NoOnboardingDelay"
                  "NormalizeMessageLinks"
                  "NoScreensharePreview"
                  "NoticesAPI"
                  "NoUnblockToJump"
                  "NSFWGateBypass"
                  "ReactErrorDecoder"
                  "ReadAllNotificationsButton"
                  "RevealAllSpoilers"
                  "ReverseImageSearch"
                  "ServerInfo"
                  "ServerListAPI"
                  "StreamerModeOnStream"
                  "SupportHelper"
                  "ThemeAttributes"
                  "Unindent"
                  "UnlockedAvatarZoom"
                  "UnsuppressEmbeds"
                  "UserSettingsAPI"
                  "ValidReply"
                  "ValidUser"
                  "VesktopPatches"
                  "VoiceChatDoubleClick"
                  "VoiceDownload"
                  "YoutubeAdblock"
                ]
                (_: {
                  enabled = true;
                })
              // {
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
              --font-primary: "${fonts.sansSerif.name}" !important;
              --font-display: "${fonts.sansSerif.name}" !important;
              --font-headline: "${fonts.sansSerif.name}" !important;
              --font-code: "${fonts.monospace.name}" !important;
            }
          '';
        };
      };
    };
}
