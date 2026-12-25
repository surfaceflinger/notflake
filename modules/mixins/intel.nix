{ den, ... }: {
  den.aspects.intel = {
    includes = [ den.aspects.baremetal ];

    nixos = { lib, ... }: {
      boot.kernelModules = [ "kvm-intel" ];
      nix-mineral.kernel-modules.disable.intelme-related = lib.mkForce false;

      services.thermald.enable = lib.mkDefault true;
    };
  };
}
