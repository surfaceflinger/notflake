{ den, ... }: {
  den.aspects.virtualisation = {
    includes = [
      (den.lib.policy.when ({ hasAspect, ... }: hasAspect den.aspects.desktop) {
        nixos = {
          programs.virt-manager.enable = true;
          virtualisation.spiceUSBRedirection.enable = true;
        };

        homeManager.dconf.settings = {
          "org/virt-manager/virt-manager" = {
            xmleditor-enabled = true;
          };

          "org/virt-manager/virt-manager/console" = {
            auto-redirect = false;
          };

          "org/virt-manager/virt-manager/new-vm" = {
            cpu-default = "host-passthrough";
            firmware = "uefi";
            graphics-type = "system";
          };
        };
      })
    ];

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
  };
}
