{
  den.aspects.desktop.nixos = {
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
