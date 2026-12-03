{
  config,
  inputs,
  nixosModules,
  pkgs,
  ...
}:
{
  imports = [
    "${inputs.nixos-hardware.result}/common/gpu/amd"
    "${inputs.nixos-hardware.result}/common/pc"
    "${inputs.nixos-hardware.result}/common/pc/ssd"
    ./audio.nix
    ./media.nix
    nixosModules.common
    nixosModules.desktop-env
    nixosModules.mixin-gaming
    nixosModules.mixin-ryzen
    nixosModules.mixin-secureboot
    nixosModules.mixin-telemetry
    nixosModules.mixin-tpm20
    nixosModules.mixin-virtualisation
    nixosModules.mixin-www
    nixosModules.niri
    nixosModules.tower
    nixosModules.user-nat
    ./storage.nix
  ];

  # base
  nixpkgs.hostPlatform = "x86_64-linux";

  # bootloader/kernel/modules
  hardware.enableRedistributableFirmware = true;
  boot = {
    kernelModules = [ "nct6775" ];
    initrd.availableKernelModules = [
      "ahci"
      "nvme"
      "sd_mod"
      "usbhid"
      "xhci_pci"
    ];
  };

  # disable wifi powersaving
  boot.extraModprobeConfig = ''
    options iwlmvm  power_scheme=1
    options iwlwifi power_save=0
  '';

  services.fwupd.enable = true;

  hardware.amdgpu.overdrive.enable = true;

  # need this for correct gpu work (capped at 220w tdp by default but it can use 280w)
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

  # rx7800xt + samsung odyssey g52a flickers on 165hz
  boot.kernelParams = [ "video=2560x1440@144" ];

  # openrgb
  services.hardware.openrgb.enable = true;

  # nix-serve-ng binary cache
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

  # gpu-screen-recorder
  programs.gpu-screen-recorder.enable = true;
  environment.systemPackages = with pkgs; [ gpu-screen-recorder-gtk ];

  # home-manager
  home-manager.sharedModules = [ ./niri.nix ];
  home-manager.users.nat = { ... }: {
    imports = [ inputs.tgexpiry.result.homeModules.tgexpiry ];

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
}
