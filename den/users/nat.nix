{ den, lib, ... }:
let
  authorizedKeys =
    ../../keys/nat.ssh.keys
    |> builtins.readFile
    |> lib.trim
    |> lib.strings.splitString "\n";
in
{
  den.aspects.nat = {
    includes = [ den.batteries.define-user ];

    user =
      {
        inputs,
        lib,
        osConfig,
        pkgs,
        ...
      }:
      {
        uid = 1111;
        hashedPassword = "$6$lR2ORA5b3eQUIqWN$W0RFJ7/5jWfajKZl2CfSwp5/BmUIzuS5OnRvksaUWmN575fubdRMybKDAFKKDnh67k6z39qjNlMLiI/drslNv1";
        extraGroups = [
          "audio"
          "dialout"
          "libvirtd"
          "networkmanager"
          "wheel"
        ];
        openssh.authorizedKeys.keys = authorizedKeys;
        packages =
          with pkgs;
          [
            ragenix
            rustscan
            swift-backup
          ]
          ++ lib.optionals osConfig.xdg.portal.enable [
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

    homeManager = { lib, osConfig, ... }: {
      imports = [
        ../../modules/home/common
      ]
      ++ lib.optionals osConfig.xdg.portal.enable [
        ../../modules/home/desktop/halloy.nix
        ../../modules/home/desktop
        ../../modules/home/niri
      ];

      programs.git.settings.user = {
        email = "nat@nekopon.pl";
        name = "nat";
      };

      services.podman.enable = osConfig.xdg.portal.enable;

      systemd.user.tmpfiles.rules = [ "D %h/Downloads 0700 - - -" ];
    };

    provides.to-hosts.nixos = { config, ... }: {
      hardware.ledger.enable = config.xdg.portal.enable;
      services.trezord.enable = config.xdg.portal.enable;
    };
  };
}
