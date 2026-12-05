{ inputs, nixosModules, ... }: {
  imports = [
    "${inputs.nixos-hardware.result}/common/pc/ssd"
    "${inputs.nixos-hardware.result}/lenovo/thinkpad/t440p"
    ../../modules/nixos/mixin-telemetry/node.nix
    nixosModules.common
    nixosModules.desktop-env
    nixosModules.laptop
    nixosModules.mixin-gaming
    nixosModules.mixin-intel
    nixosModules.mixin-secureboot
    nixosModules.niri
    nixosModules.user-nat
    ./power.nix
    ./storage.nix
  ];

  boot.initrd.availableKernelModules = [
    "ahci"
    "ehci_pci"
    "rtsx_pci_sdmmc"
    "sd_mod"
    "sr_mod"
    "usb_storage"
    "xhci_pci"
  ];

  services.fwupd.enable = true;

  services.zcfan = {
    enable = true;
    settings = {
      low_temp = 80;
      med_temp = 90;
      max_temp = 95;
      watchdog_secs = 60;
    };
  };

  # aspm causes issues on this host
  services.autoaspm.enable = false;

  home-manager.sharedModules = [ ./niri.nix ];
}
