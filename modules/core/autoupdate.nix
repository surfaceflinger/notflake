{
  den,
  inputs,
  self,
  ...
}:
let
  mkRemotes = operation: [
    {
      name = "origin";
      url = "https://github.com/surfaceflinger/notflake.git";
      branches.main = {
        name = "master";
        inherit operation;
      };
      poller.period = 300;
    }
  ];
in
{
  den.aspects.core = {
    includes = [
      (den.lib.policy.when ({ hasAspect, ... }: hasAspect den.aspects.telemetry) {
        prometheusTargets = [
          {
            job = "comin";
            port = 4243;
            labels.service = "comin";
          }
        ];
      })
    ];

    nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        imports = [ inputs.comin.nixosModules.comin ];

        services.comin = {
          enable = true;
          package = self.packages.${pkgs.stdenv.hostPlatform.system}.comin;
          repositoryType = "nix";
          systemAttr = "nixosConfigurations.${config.networking.hostName}";
          buildAttemptsLimit = 3;
          buildRetryTimer = 300;
          remotes = lib.mkDefault (mkRemotes "boot");
          exporter = {
            listen_address = "0.0.0.0";
            port = 4243;
          };
        };

        systemd.services.comin.path = [ pkgs.tack ];
      };
  };

  den.aspects.server.nixos = { pkgs, ... }: {
    services.comin.remotes = mkRemotes "switch";

    systemd.services.autoupdate-reboot = {
      description = "Reboot when kernel, initrd, or systemd changed";
      unitConfig.ConditionPathExists = "/run/booted-system";
      serviceConfig.Type = "oneshot";
      path = [
        pkgs.coreutils
        pkgs.systemd
      ];
      script = ''
        for target in kernel initrd kernel-modules systemd; do
          booted="$(readlink -f "/run/booted-system/$target")"
          current="$(readlink -f "/run/current-system/$target")"
          if [ "$booted" != "$current" ]; then
            echo "rebooting: $target changed ($booted -> $current)"
            exec systemctl reboot
          fi
        done
      '';
    };

    systemd.timers.autoupdate-reboot = {
      description = "Maintenance-window reboot check after live switch";
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "04:00";
        RandomizedDelaySec = "30m";
        Persistent = false;
      };
    };
  };

  den.aspects.laptop.nixos = { pkgs, ... }: {
    systemd.services.comin.unitConfig.ConditionACPower = true;

    services.udev.extraRules = ''
      SUBSYSTEM=="power_supply", ENV{POWER_SUPPLY_TYPE}=="Mains", ACTION=="change", ENV{POWER_SUPPLY_ONLINE}=="1", RUN+="${pkgs.systemd}/bin/systemctl start --no-block comin.service"
      SUBSYSTEM=="power_supply", ENV{POWER_SUPPLY_TYPE}=="Mains", ACTION=="change", ENV{POWER_SUPPLY_ONLINE}=="0", RUN+="${pkgs.systemd}/bin/systemctl stop --no-block comin.service"
    '';
  };
}
