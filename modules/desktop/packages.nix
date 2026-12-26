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
      nomacs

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
