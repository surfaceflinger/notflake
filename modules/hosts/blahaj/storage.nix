{
  den.aspects.blahaj.nixos = {
    networking.hostId = "b84cacfe";

    boot.zfs.extraPools = [
      "smolhaj"
      "ikea"
    ];

    fileSystems."/boot".device = "/dev/disk/by-partlabel/blahajEFI";
    # mount before activation installs the declarative gpu configuration
    fileSystems."/etc/lact" = {
      device = "blahaj/NixOS/etc/lact";
      fsType = "zfs";
      options = [ "zfsutil" ];
      neededForBoot = true;
    };

    systemd.tmpfiles.rules = [ "z /vol/Games 0700 nat users - -" ];
  };
}
