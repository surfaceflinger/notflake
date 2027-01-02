{ den, lib, ... }:
let
  inherit (den.lib.policy) pipe;
in
{
  den.policies.fleet-prometheus-targets =
    {
      user ? null,
      ...
    }:
    lib.optional (user == null) (
      pipe.from "prometheusTargets" [
        (pipe.collectAll ({ host, ... }: host ? name))
        pipe.withProvenance
      ]
    );

  den.aspects.skogsduva = {
    includes = [ den.policies.fleet-prometheus-targets ];

    nixos =
      {
        config,
        lib,
        prometheusTargets,
        ...
      }:
      let
        prom = config.services.prometheus;
        grafana = config.services.grafana.settings.server;
        jsonExporter = prom.exporters.json;
        nodePort = prom.exporters.node.port;
        local = {
          host = config.networking.hostName;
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

        externalNodeConfigs = [
          (target nodePort "_gateway" { role = "router"; })
          (target nodePort "sucrose" { role = "agent"; })
        ];

        # den.lib.policy.when evaluates negated guards eagerly before later includes (e.g. vm) are seen
        fleetJobs =
          prometheusTargets
          |> lib.filter (
            entry: !(entry.value.job == "smartctl" && entry.source.host.hasAspect den.aspects.vm)
          )
          |> lib.groupBy (entry: entry.value.job)
          |> lib.mapAttrsToList (
            name: entries:
            let
              first = (builtins.head entries).value;
              labelsFor =
                entry:
                entry.value.labels
                // lib.optionalAttrs (name == "node") {
                  role = if entry.source.host.hasAspect den.aspects.server then "server" else "workstation";
                };
            in
            {
              job_name = name;
              static_configs =
                map (entry: target entry.value.port entry.source.host.name (labelsFor entry)) entries
                ++ lib.optionals (name == "node") externalNodeConfigs;
            }
            // lib.optionalAttrs (first.metricsPath != null) { metrics_path = first.metricsPath; }
            // lib.optionalAttrs (first.scrapeInterval != null) { scrape_interval = first.scrapeInterval; }
          );
      in
      {
        services.prometheus.scrapeConfigs = [
          (job "prometheus" prom.port [ prom.listenAddress ] local)
          (job "grafana" grafana.http_port [ "[${grafana.http_addr}]" ] local)
          (job "json_exporter" jsonExporter.port [ jsonExporter.listenAddress ] local)
          (
            job "node-lowpower" nodePort [ "valetudo-floor" "valetudo-ground" ] { role = "vacuum"; }
            // {
              scrape_interval = "60s";
            }
          )
        ]
        ++ fleetJobs;
      };
  };
}
