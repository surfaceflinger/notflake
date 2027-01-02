{ den, root, ... }: {
  den.hosts.aarch64-linux.jattelik.users.nat = { };

  den.aspects.jattelik = {
    prometheusTargets = [
      {
        job = "snowflake";
        port = 9999;
        labels.service = "snowflake";
        metricsPath = "/internal/metrics";
      }
    ];

    includes = [
      den.aspects.server
      den.aspects.telemetry
      den.aspects.vm
      den.aspects.www
    ];

    nixos = { pkgs, ... }: {
      boot.initrd.availableKernelModules = [
        "sr_mod"
        "virtio_scsi"
      ];

      # netcup has no dhcp and its metadata service breaks cloud-init
      systemd.network.networks."1-wan" = {
        matchConfig.Name = "enp7s0";
        address = [
          "2a0a:4cc0:80:41c1::1/64"
          "152.53.113.46/22"
        ];
        routes = [
          { Gateway = "fe80::1"; }
          { Gateway = "152.53.112.1"; }
        ];
        linkConfig.RequiredForOnline = "routable";
        cakeConfig = {
          Bandwidth = "2500M";
          PriorityQueueingPreset = "besteffort";
        };
      };

      services.snowflake-proxy = {
        enable = true;
        capacity = 100;
        extraFlags = [
          "-metrics"
          "-metrics-address"
          "0.0.0.0"
        ];
      };

      environment.systemPackages = [ pkgs.archisteamfarm ];

      age.secrets.googlebackup = {
        file = root + "/secrets/googlebackup.age";
        mode = "500";
        owner = "nat";
      };
    };
  };
}
