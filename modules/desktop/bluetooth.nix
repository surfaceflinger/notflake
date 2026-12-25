{
  den.aspects.desktop.nixos = {
    nix-mineral.kernel-modules.disable.bluetooth-related = false;

    hardware.bluetooth = {
      enable = true;
      powerOnBoot = false;
      settings.General = {
        Experimental = true;
        KernelExperimental = true;
      };
    };
  };
}
