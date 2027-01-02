{
  den.aspects.desktop.homeManager =
    { config, lib, ... }:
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
        (bind "pcmanfm-qt.desktop" [ "inode/directory" ])
        (bind "lxqt-archiver.desktop" [
          "application/gzip"
          "application/vnd.comicbook-rar"
          "application/vnd.comicbook+zip"
          "application/vnd.rar"
          "application/x-7z-compressed"
          "application/x-cbr"
          "application/x-cbz"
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
        (bind "qpdfview.desktop" [
          "application/pdf"
          "application/postscript"
          "application/x-pdf"
          "image/pdf"
          "image/vnd.djvu"
          "image/x-djvu"
          "image/x-pdf"
          "text/pdf"
          "text/x-pdf"
        ])
        (bind "NotepadNext.desktop" [
          "text/csv"
          "text/markdown"
          "text/plain"
        ])
      ];
    in
    {
      xdg.autostart.enable = true;

      xdg.mimeApps = {
        enable = false;
        associations.added = config.xdg.mimeApps.defaultApplications;
        defaultApplications = associations;
      };

      # keep ~/.config/mimeapps.list writable for GUI changes; Nix defaults take precedence
      xdg.configFile."niri-mimeapps.list".text = lib.generators.toINI { } {
        "Added Associations" = lib.mapAttrs (
          _: lib.concatStringsSep ";"
        ) config.xdg.mimeApps.associations.added;
        "Default Applications" = lib.mapAttrs (
          _: lib.concatStringsSep ";"
        ) config.xdg.mimeApps.defaultApplications;
      };
    };
}
