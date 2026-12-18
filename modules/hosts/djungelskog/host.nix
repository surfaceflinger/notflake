{ den, inputs, ... }: {
  den.hosts.x86_64-linux.djungelskog.users.nat = { };

  den.aspects.djungelskog = {
    includes = [
      den.aspects.telemetry.node
      den.aspects.desktop
      den.aspects.laptop
      den.aspects.gaming
      den.aspects.intel
      den.aspects.secureboot
      den.aspects.niri
    ];

    nixos = {
      imports = [
        "${inputs.nixos-hardware}/common/pc/ssd"
        "${inputs.nixos-hardware}/lenovo/thinkpad/t440p"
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
    };
  };
}
