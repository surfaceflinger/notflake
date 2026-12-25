{
  den.aspects.skogsduva.nixos =
    { config, pkgs, ... }:
    let
      exporter = config.services.prometheus.exporters.json;
      target = "http://127.0.0.1:${toString config.services.monero.rpc.port}/get_info";

      # restricted get_info redacts peer counts, update status and exact database size
      fields = [
        "adjusted_time"
        "block_size_limit"
        "block_size_median"
        "block_weight_limit"
        "block_weight_median"
        "busy_syncing"
        "credits"
        "cumulative_difficulty"
        "cumulative_difficulty_top64"
        "difficulty"
        "difficulty_top64"
        "height"
        "mainnet"
        "offline"
        "restricted"
        "stagenet"
        "synchronized"
        "target"
        "target_height"
        "testnet"
        "tx_count"
        "tx_pool_size"
        "untrusted"
      ];
    in
    {
      services.prometheus.exporters.json = {
        enable = true;
        listenAddress = "[::1]";
        configFile = (pkgs.formats.yaml { }).generate "json-exporter-config.yml" {
          modules.monero.metrics = map (field: {
            name = "monero_${field}";
            path = "{.${field}}";
            # the Config struct has no yaml tag, so the key is not value_type
            valuetype = "gauge";
          }) fields;
        };
      };

      services.prometheus.scrapeConfigs = [
        {
          job_name = "json";
          metrics_path = "/probe";
          params = {
            module = [ "monero" ];
            target = [ target ];
          };
          static_configs = [
            {
              targets = [ "${exporter.listenAddress}:${toString exporter.port}" ];
              labels = {
                host = config.networking.hostName;
                instance = target;
                service = "monero";
              };
            }
          ];
        }
      ];
    };
}
