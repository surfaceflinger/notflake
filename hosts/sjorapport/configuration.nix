{ inputs, pkgs, ... }: {
  imports = [
    "${inputs.nixos-hardware}/framework/12-inch/13th-gen-intel"
    ../../modules/nixos/mixin-telemetry/node.nix
    ../../modules/nixos/desktop-env
    ../../modules/nixos/laptop
    ../../modules/nixos/mixin-gaming
    ../../modules/nixos/mixin-intel
    ../../modules/nixos/mixin-secureboot
    ../../modules/nixos/mixin-tpm20
    ../../modules/nixos/mixin-virtualisation
    ../../modules/nixos/niri
    ./power.nix
    ./storage.nix
  ];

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
}
