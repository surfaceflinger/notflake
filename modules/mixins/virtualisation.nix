{ den, ... }: {
  den.aspects.virtualisation = {
    nixos = {
      virtualisation.libvirtd = {
        enable = true;
        qemu = {
          runAsRoot = false;
          swtpm.enable = true;
        };
      };

      boot.kernelModules = [
        "vfio"
        "vfio_iommu_type1"
        "vfio_pci"
      ];
    };

    desktop = {
      includes = [ den.aspects.virtualisation ];

      nixos = {
        programs.virt-manager.enable = true;
        virtualisation.spiceUSBRedirection.enable = true;
      };
    };
  };
}
