{ inputs, ... }: {
  den.aspects.desktop = {
    nixos = { pkgs, ... }: {
      environment.systemPackages = with pkgs; [
        # desktop software
        ffmpegthumbnailer
        kdePackages.ark
        kdePackages.dolphin
        kdePackages.okular
        krita
        #mat2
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

    provides.nat.homeManager = { pkgs, ... }: {
      home.packages = with pkgs; [
        caido-desktop
        comaps
        kdePackages.tokodon
        rssguard
        signal-desktop
        feather
        ledger-live-desktop
        trezor-suite
        buildah
        gh
        gnumake
        hcloud
        kubectl
        kubectl-cnpg
        kubectl-df-pv
        kubectl-images
        kubectl-neat
        kubectl-rabbitmq
        kubeconform
        kubelogin-oidc
        kubernetes-helm
        (openbao.override { withUi = false; })
        opentofu
        packer
        postgresql
        scaleway-cli
        talosctl
        tflint
        android-tools
        binsider
        inputs.kagi-cli.packages.${pkgs.stdenv.hostPlatform.system}.default
        nodejs
        python3Packages.python
      ];
    };
  };
}
