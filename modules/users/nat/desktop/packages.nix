{ inputs, ... }: {
  den.aspects.nat.provides.desktop.homeManager = { pkgs, ... }: {
    home.packages = with pkgs; [
      # desktop
      caido-desktop
      comaps
      kdePackages.tokodon
      rssguard
      signal-desktop

      # crypto
      feather
      ledger-live-desktop
      trezor-suite

      # infra
      buildah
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

      # dev
      android-tools
      binsider
      deadnix
      gh
      gnumake
      inputs.kagi-cli.packages.${pkgs.stdenv.hostPlatform.system}.default
      nixfmt
      nodejs
      python3Packages.python
      shellcheck
      statix
    ];
  };
}
