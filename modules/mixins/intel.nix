{ den, ... }: {
  den.aspects.intel = {
    includes = [ den.aspects.baremetal ];

    nixos = { lib, ... }: {
      boot.kernelModules = [ "kvm-intel" ];
      nix-mineral.kernel-modules.disable.intelme-related = lib.mkForce false;

      services.hardware.openrgb.motherboard = "intel";
      services.thermald.enable = lib.mkDefault true;
    };
  };
}
