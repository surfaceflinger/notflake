{ lib, nixosModules, ... }: {
  imports = [ nixosModules.mixin-baremetal ];

  nixpkgs.hostPlatform = "x86_64-linux";

  boot.kernelModules = [ "kvm-intel" ];
  nix-mineral.kernel-modules.disable.intelme-related = lib.mkForce false;

  services.hardware.openrgb.motherboard = "intel";
  services.thermald.enable = lib.mkDefault true;
}
