{
  den.aspects.core.nixos = { lib, ... }: {
    boot.loader.limine = {
      enable = true;
      enableEditor = lib.mkDefault true;
    };
  };
}
