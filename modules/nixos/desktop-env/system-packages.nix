{ pkgs, ... }: {
  # other software
  environment.systemPackages = with pkgs; [
    # desktop software
    ffmpegthumbnailer
    kdePackages.ark
    kdePackages.dolphin
    kdePackages.elisa
    kdePackages.okular
    krita
    mat2
    nomacs

    # media
    ffmpeg-headless
    yt-dlp_git

    # system utilities
    libva-utils
    mesa-demos
    (nvtop.override { nvidia = false; })
  ];
}
