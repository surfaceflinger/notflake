{ inputs, lib, ... }: {
  imports = [ inputs.autoaspm.result.nixosModules.default ];

  hardware.enableRedistributableFirmware = true;
  services.autoaspm.enable = lib.mkDefault true;
}
