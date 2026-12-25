{
  den.aspects.desktop.nixos = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      # desktop software
      ffmpegthumbnailer
      kdePackages.ark
      kdePackages.dolphin
      kdePackages.okular
      krita
      mat2
      # share krita's opencv and ffmpeg builds
      (nomacs.override { opencv4 = opencv4.override { ffmpeg_8-headless = ffmpeg_8; }; })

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
