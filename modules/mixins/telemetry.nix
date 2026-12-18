{ den, ... }: {
  den.aspects.telemetry = {
    includes = [ den.aspects.telemetry.node ];

    nixos = { lib, ... }: {
      services.prometheus.exporters = {
        chrony.enable = true;
        smartctl.enable = lib.mkDefault true;
        zfs.enable = true;
      };
    };

    node.nixos = {
      services.prometheus.exporters.node = {
        enable = true;
        # the zfs collector also exposes arcstats, which the kernel reports as
        # used memory and MemAvailable does not count
        enabledCollectors = [
          "drm"
          "ethtool"
          "qdisc"
          "wifi"
          "zfs"
        ];
      };
    };
  };
}
