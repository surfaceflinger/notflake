{
  den.aspects.core.nixos = { lib, ... }: {
    boot.loader = {
      efi.canTouchEfiVariables = false;
      limine = {
        enable = true;
        efiSupport = true;
        enableEditor = lib.mkDefault true;
      };
    };
  };
}
