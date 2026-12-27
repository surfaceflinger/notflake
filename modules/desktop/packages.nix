{ self, ... }: {
  den.aspects.desktop.nixos = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      # desktop software
      ffmpegthumbnailer
      krita
      lxqt.lxqt-archiver
      mat2
      nomacs
      self.packages.${pkgs.stdenv.hostPlatform.system}.pcmanfm-qt-no-desktop-pref
      # qpdfview supports Qt6 when built against Qt6's poppler and tools
      (qpdfview.override { libsForQt5 = qt6Packages; })

      # media
      ffmpeg-headless
      yt-dlp

      # system utilities
      libva-utils
      mesa-demos
      (nvtop.override { nvidia = false; })
    ];
  };
}
