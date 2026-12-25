{
  den.aspects.skogsduva.nixos =
    { config, pkgs, ... }:
    let
      prom = config.services.prometheus;
    in
    {
      services.prometheus = {
        enable = true;
        webExternalUrl = "https://prometheus.natalia.ovh/";
        retentionTime = "31d";
        listenAddress = "[::1]";
        globalConfig = {
          scrape_interval = "10s";
          scrape_timeout = "5s";
        };
        ruleFiles = [
          ((pkgs.formats.yaml { }).generate "recording-rules.yml" {
            groups = [
              {
                name = "memory";
                interval = "30s";
                rules = [
                  {
                    # count reclaimable ARC as available memory; non-ZFS hosts fall back to MemAvailable
                    record = "node:memory_available_with_arc_bytes";
                    expr = "node_memory_MemAvailable_bytes + clamp_min(node_zfs_arc_size - node_zfs_arc_c_min, 0) or node_memory_MemAvailable_bytes";
                  }
                ];
              }
            ];
          })
        ];
      };

      services.caddy.virtualHosts."https://prometheus.natalia.ovh" = {
        logFormat = "output discard";
        extraConfig = ''
          import common

          bind [fd7a:115c:a1e0::ed01:8243] [::1]

          reverse_proxy ${prom.listenAddress}:${toString prom.port}
        '';
      };
    };
}
