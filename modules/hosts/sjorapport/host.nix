{ den, inputs, ... }: {
  den.hosts.x86_64-linux.sjorapport.users.nat = { };

  den.aspects.sjorapport = {
    includes = [
      den.aspects.desktop
      den.aspects.ethereum.provides.development
      den.aspects.ethereum.provides.node
      den.aspects.gaming
      den.aspects.intel
      den.aspects.laptop
      den.aspects.niri
      den.aspects.secureboot
      den.aspects.telemetry.provides.node
      den.aspects.tpm20
      den.aspects.virtualisation
    ];

    nixos = {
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

      hardware.intelgpu = {
        driver = "xe";
        vaapiDriver = "intel-media-driver";
      };
      boot.kernelParams = [
        "i915.force_probe=!a721"
        "xe.force_probe=a721"
      ];

      # waydroid's 32-bit bionic needs the vsyscall page and 32-bit vdso
      nix-mineral.settings.kernel = {
        vsyscall = true;
        vdso32 = true;
      };

      virtualisation.waydroid.enable = true;

      services.iio-niri.enable = true;
    };
  };
}
