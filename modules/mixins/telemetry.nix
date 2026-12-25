{ den, ... }: {
  den.aspects.telemetry = {
    includes = [
      den.aspects.telemetry.node
      (den.lib.policy.when ({ hasAspect, ... }: hasAspect den.aspects.www) {
        nixos.services.caddy = {
          globalConfig = ''
            metrics {
              per_host
            }
          '';
          virtualHosts.":2019" = {
            logFormat = "output discard";
            extraConfig = ''
              route /metrics {
                metrics
              }
            '';
          };
        };
      })
    ];

    nixos = { lib, ... }: {
      services.prometheus.exporters = {
        chrony.enable = true;
        smartctl.enable = lib.mkDefault true;
        zfs.enable = true;
      };
    };

    node = {
      includes = [
        (den.lib.policy.when ({ hasAspect, ... }: hasAspect den.aspects.server) {
          nixos.services.prometheus.exporters.node.enabledCollectors = [
            "processes"
            "systemd"
          ];
        })
      ];

      nixos = { config, lib, ... }: {
        # ProtectHome=yes makes statfs("/home") report /run's tmpfs capacity
        systemd.services.prometheus-node-exporter.serviceConfig = {
          ProtectHome = lib.mkForce "read-only";
          InaccessiblePaths = [
            "-/root"
            "-/run/user"
          ]
          ++ (
            config.users.users
            |> lib.filterAttrs (_: user: user.isNormalUser)
            |> lib.mapAttrsToList (_: user: "-${user.home}")
          );
        };

        services.prometheus.exporters.node = {
          enable = true;
          enabledCollectors = [
            "drm"
            "ethtool"
            "qdisc"
            "wifi"
          ];
        };
      };
    };
  };
}
