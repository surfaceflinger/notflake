{
  config,
  inputs,
  nixosModules,
  ...
}:
{
  imports = [
    "${inputs.nixos-hardware.result}/common/cpu/amd/pstate.nix"
    nixosModules.mixin-baremetal
  ];

  nixpkgs.hostPlatform = "x86_64-linux";

  boot = {
    extraModulePackages = [ config.boot.kernelPackages.zenpower ];
    kernelModules = [
      "kvm-amd"
      "zenpower"
    ];
    blacklistedKernelModules = [ "k10temp" ];
  };

  services.hardware.openrgb.motherboard = "amd";
}
