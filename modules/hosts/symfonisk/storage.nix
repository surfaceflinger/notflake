{
  den.aspects.symfonisk.nixos = {
    networking.hostId = "978a106b";

    fileSystems."/boot".device = "/dev/disk/by-partuuid/98b5fda4-9c20-4049-90ac-18be204ba828";
  };
}
