{ inputs, ... }: {
  den.aspects.baremetal.nixos = { lib, ... }: {
    imports = [ inputs.autoaspm.nixosModules.default ];

    hardware.enableRedistributableFirmware = true;
    services.autoaspm.enable = lib.mkDefault true;
  };
}
