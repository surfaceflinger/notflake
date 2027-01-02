{ den, lib, ... }: {
  den.attributes.prometheusTargets = {
    description = "Prometheus scrape targets exported by a host";
    type = lib.types.submodule {
      options = {
        job = lib.mkOption { type = lib.types.str; };
        port = lib.mkOption { type = lib.types.port; };
        labels = lib.mkOption {
          type = lib.types.attrsOf lib.types.str;
          default = { };
        };
        metricsPath = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
        };
        scrapeInterval = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
        };
      };
    };
  };

  den.aspects.telemetry = {
    prometheusTargets = [
      {
        job = "chrony";
        port = 9123;
      }
      {
        job = "node";
        port = 9100;
      }
      {
        job = "smartctl";
        port = 9633;
      }
      {
        job = "zfs";
        port = 9134;
      }
    ];

    includes = [
      den.aspects.telemetry.provides.node
      (den.lib.policy.when ({ hasAspect, ... }: hasAspect den.aspects.www) {
        prometheusTargets = [
          {
            job = "caddy";
            port = 2019;
            labels.service = "caddy";
          }
        ];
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

    provides.node = {
      includes = [
        (den.lib.policy.when ({ hasAspect, ... }: hasAspect den.aspects.server) {
          nixos.services.prometheus.exporters.node.enabledCollectors = [
            "processes"
            "systemd"
          ];
        })
        (den.lib.policy.when ({ hasAspect, ... }: hasAspect den.aspects.laptop) {
          prometheusTargets = [
            {
              job = "node-laptop";
              port = 9100;
              labels.role = "laptop";
              scrapeInterval = "60s";
            }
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
