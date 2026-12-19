{ den, inputs, ... }: {
  den.hosts.x86_64-linux.sjorapport.users.nat = { };

  den.aspects.sjorapport = {
    includes = [
      den.aspects.telemetry.node
      den.aspects.ethereum.node
      den.aspects.ethereum.development
      den.aspects.desktop
      den.aspects.laptop
      den.aspects.gaming
      den.aspects.intel
      den.aspects.secureboot
      den.aspects.tpm20
      den.aspects.virtualisation.desktop
      den.aspects.niri
    ];

    nixos = { pkgs, ... }: {
      imports = [ "${inputs.nixos-hardware}/framework/12-inch/13th-gen-intel" ];

      boot.initrd = {
        kernelModules = [ "intel_pmc_core" ];
        availableKernelModules = [
          "nvme"
          "sd_mod"
          "usb_storage"
          "xhci_pci"
        ];
      };

      hardware.intelgpu.driver = "xe";
      boot.kernelParams = [
        "i915.force_probe=!a721"
        "xe.force_probe=a721"
      ];

      # waydroid's 32-bit bionic needs the vsyscall page and 32-bit vdso
      nix-mineral.settings.kernel = {
        vsyscall = true;
        vdso32 = true;
      };

      virtualisation.waydroid = {
        enable = true;
        package = pkgs.waydroid-nftables;
      };

      services.iio-niri.enable = true;
    };
  };
}
