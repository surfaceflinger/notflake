{
  den,
  inputs,
  self,
  ...
}:
{
  den.hosts.x86_64-linux.blahaj.users.nat = { };

  den.aspects.blahaj = {
    includes = [
      den.aspects.desktop
      den.aspects.gaming
      den.aspects.ryzen
      den.aspects.secureboot
      den.aspects.telemetry
      den.aspects.tpm20
      den.aspects.virtualisation.desktop
      den.aspects.www
      den.aspects.niri
      den.aspects.tower
    ];

    nixos = { config, pkgs, ... }: {
      imports = [
        "${inputs.nixos-hardware}/common/gpu/amd"
        "${inputs.nixos-hardware}/common/pc"
        "${inputs.nixos-hardware}/common/pc/ssd"
      ];

      boot = {
        kernelModules = [ "nct6775" ];
        initrd.availableKernelModules = [
          "ahci"
          "nvme"
          "sd_mod"
          "usbhid"
          "xhci_pci"
        ];
        extraModprobeConfig = ''
          options iwlmvm  power_scheme=1
          options iwlwifi power_save=0
        '';
        # rx7800xt + samsung odyssey g52a flickers on 165hz
        kernelParams = [ "video=2560x1440@144" ];
      };

      services.fwupd.enable = true;

      hardware.amdgpu.overdrive.enable = true;

      # default power cap is 220w; card is rated for 280w
      services.lact = {
        enable = true;
        settings = {
          version = 7;
          daemon = {
            log_level = "info";
            admin_group = "wheel";
          };
          gpus."1002:747E-1DA2:475A-0000:0b:00.0" = {
            power_cap = 280.0;
            max_core_clock = 2475;
          };
        };
      };

      services.hardware.openrgb.enable = true;

      networking.firewall.allowedTCPPorts = [ 30909 ];
      services.nix-serve = {
        enable = true;
        package = pkgs.nix-serve-ng;
        bindAddress = "127.0.0.1";
        port = 30908;
      };
      services.caddy.virtualHosts.":30909".extraConfig = ''
        encode zstd gzip {
          match {
            header Content-Type application/x-nix-archive
          }
        }
        reverse_proxy ${config.services.nix-serve.bindAddress}:${toString config.services.nix-serve.port}
      '';

      programs.gpu-screen-recorder.enable = true;
      environment.systemPackages = [
        pkgs.gpu-screen-recorder-gtk
        self.packages.${pkgs.stdenv.hostPlatform.system}.bigmoeonedge
      ];
    };

    homeManager = {
      imports = [ inputs.tgexpiry.homeModules.tgexpiry ];

      # external media pool; the - prefix tolerates paths that are not mounted
      systemd.user.services.rtorrent.Service.ReadWritePaths = [
        "-/vol/ikea/Other"
        "-/vol/ikea/Media/Music/DL"
        "-/vol/ikea/Media/Videos/Anime"
        "-/vol/ikea/Media/Videos/Other"
        "-/vol/ikea/Other/Torrents"
      ];

      services.tgexpiry.enable = true;
    };
  };
}
