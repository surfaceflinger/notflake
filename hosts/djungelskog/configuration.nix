{ inputs, ... }: {
  imports = [
    "${inputs.nixos-hardware}/common/pc/ssd"
    "${inputs.nixos-hardware}/lenovo/thinkpad/t440p"
    ../../modules/nixos/mixin-telemetry/node.nix
    ../../modules/nixos/desktop-env
    ../../modules/nixos/laptop
    ../../modules/nixos/mixin-gaming
    ../../modules/nixos/mixin-intel
    ../../modules/nixos/mixin-secureboot
    ../../modules/nixos/niri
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
}
