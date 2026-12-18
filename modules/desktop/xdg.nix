{
  den.aspects.desktop.homeManager =
    {
      lib,
      osConfig,
      pkgs,
      ...
    }:
    let
      bind = app: mimes: lib.genAttrs mimes (_: [ app ]);

      associations = lib.mergeAttrsList [
        (bind "Schizofox.desktop" [
          "application/json"
          "application/x-extension-htm"
          "application/x-extension-html"
          "application/x-extension-shtml"
          "application/x-extension-xht"
          "application/x-extension-xhtml"
          "application/xhtml+xml"
          "text/html"
          "x-scheme-handler/about"
          "x-scheme-handler/ftp"
          "x-scheme-handler/http"
          "x-scheme-handler/https"
          "x-scheme-handler/unknown"
        ])
        (bind "org.kde.dolphin.desktop" [ "inode/directory" ])
        (bind "org.equeim.Rtremotesf.desktop" [
          "application/x-bittorrent"
          "x-scheme-handler/magnet"
        ])
        (bind "vesktop.desktop" [ "x-scheme-handler/discord" ])
        (bind "slack.desktop" [ "x-scheme-handler/slack" ])
        (bind "steam.desktop" [
          "x-scheme-handler/steam"
          "x-scheme-handler/steamlink"
        ])
        (bind "org.telegram.desktop.desktop" [ "x-scheme-handler/tg" ])
        (bind "org.kde.ark.desktop" [
          "application/gzip"
          "application/vnd.rar"
          "application/x-7z-compressed"
          "application/x-compressed-tar"
          "application/x-tar"
          "application/x-xz"
          "application/zip"
          "application/zstd"
        ])
        (bind "mpv.desktop" [
          "audio/aac"
          "audio/aiff"
          "audio/flac"
          "audio/mp3"
          "audio/mp4"
          "audio/mpeg"
          "audio/mpegurl"
          "audio/ogg"
          "audio/opus"
          "audio/wav"
          "audio/webm"
          "audio/x-aac"
          "audio/x-aiff"
          "audio/x-flac"
          "audio/x-m4a"
          "audio/x-matroska"
          "audio/x-mp3"
          "audio/x-mpegurl"
          "audio/x-ms-wma"
          "audio/x-wav"
          "video/3gpp"
          "video/mp2t"
          "video/mp4"
          "video/mpeg"
          "video/ogg"
          "video/quicktime"
          "video/webm"
          "video/x-flv"
          "video/x-m4v"
          "video/x-matroska"
          "video/x-msvideo"
          "video/x-ms-wmv"
        ])
        (bind "org.nomacs.ImageLounge.desktop" [
          "image/apng"
          "image/avif"
          "image/bmp"
          "image/gif"
          "image/heic"
          "image/jp2"
          "image/jpeg"
          "image/jxl"
          "image/png"
          "image/qoi"
          "image/svg+xml"
          "image/tiff"
          "image/vnd.microsoft.icon"
          "image/webp"
          "image/x-icon"
          "image/x-qoi"
        ])
        (bind "org.kde.okular.desktop" [
          "application/pdf"
          "application/vnd.comicbook+zip"
          "application/vnd.comicbook-rar"
          "application/x-cbr"
          "application/x-cbz"
        ])
        (bind "NotepadNext.desktop" [
          "text/csv"
          "text/markdown"
          "text/plain"
        ])
      ];

      autostart = map pkgs.makeDesktopItem (
        [
          {
            name = "schizofox";
            desktopName = "Schizofox";
            exec = "schizofox";
          }
          {
            name = "vesktop";
            desktopName = "Vesktop";
            exec = "vesktop";
          }
          {
            name = "telegram";
            desktopName = "Telegram";
            exec = "Telegram";
          }
          {
            name = "halloy";
            desktopName = "Halloy";
            exec = "halloy";
          }
        ]
        ++ lib.optional osConfig.programs.steam.enable {
          name = "steam";
          desktopName = "Steam";
          exec = "steam -silent";
        }
      );
    in
    {
      xdg.autostart = {
        enable = true;
        entries = map (entry: "${entry}/share/applications/${entry.name}") autostart;
      };

      xdg.mimeApps = {
        enable = true;
        associations.added = associations;
        defaultApplications = associations;
      };
    };
}
