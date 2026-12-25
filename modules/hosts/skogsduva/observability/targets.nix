{
  den.aspects.skogsduva.nixos =
    { config, lib, ... }:
    let
      prom = config.services.prometheus;
      grafana = config.services.grafana.settings.server;
      jsonExporter = prom.exporters.json;
      nodePort = prom.exporters.node.port;
      local = {
        host = config.networking.hostName;
      };

      telemetry = {
        blahaj = "workstation";
        jattelik = "server";
        skogsduva = "server";
      };
      telemetryHosts = builtins.attrNames telemetry;
      nodeRoles = telemetry // {
        _gateway = "router";
        sucrose = "agent";
      };

      # dashboards join exporters on host, even when the scrape address is loopback
      target = port: host: labels: {
        targets = [ "${host}:${toString port}" ];
        labels = {
          inherit host;
        }
        // labels;
      };
      job = name: port: hosts: labels: {
        job_name = name;
        static_configs = map (host: target port host labels) hosts;
      };
    in
    {
      services.prometheus.scrapeConfigs = [
        (job "prometheus" prom.port [ prom.listenAddress ] local)
        (job "grafana" grafana.http_port [ "[${grafana.http_addr}]" ] local)
        {
          job_name = "node";
          static_configs = lib.mapAttrsToList (host: role: target nodePort host { inherit role; }) nodeRoles;
        }
        (
          job "node-lowpower" nodePort [ "valetudo-floor" "valetudo-ground" ] { role = "vacuum"; }
          // {
            scrape_interval = "60s";
          }
        )
        (
          job "node-laptop" nodePort [ "djungelskog" "sjorapport" ] { role = "laptop"; }
          // {
            scrape_interval = "60s";
          }
        )
        (job "json_exporter" jsonExporter.port [ jsonExporter.listenAddress ] local)
        (job "caddy" 2019 telemetryHosts { service = "caddy"; })
        (job "gotosocial" 2020 [ "jattelik" ] { service = "gotosocial"; })
        (job "chrony" prom.exporters.chrony.port telemetryHosts { })
        (job "smartctl" prom.exporters.smartctl.port [ "blahaj" "skogsduva" ] { })
        (job "zfs" prom.exporters.zfs.port telemetryHosts { })
        (job "kubo" 2021 [ "jattelik" ] { service = "ipfs"; })
        (
          job "snowflake" 9999 [ "jattelik" ] { service = "snowflake"; }
          // {
            metrics_path = "/internal/metrics";
          }
        )
      ];
    };
}
