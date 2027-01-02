{
  den.aspects.jattelik = {
    prometheusTargets = [
      {
        job = "gotosocial";
        port = 2020;
        labels.service = "gotosocial";
      }
    ];

    nixos =
      let
        account-domain = "blahaj.pl";
        host = "gts.${account-domain}";
        metricsPort = "9464";
        port = 18740;
      in
      {
        services.gotosocial = {
          enable = true;
          settings = {
            inherit host port account-domain;
            advanced-rate-limit-requests = 1000;
            bind-address = "::1";
            metrics-enabled = true;
            statuses-cleanup-remote-older-than = "6 months";
          };
        };

        systemd.services.gotosocial.environment.OTEL_EXPORTER_PROMETHEUS_PORT = metricsPort;

        services.caddy.virtualHosts."${account-domain}".extraConfig = ''
          redir /.well-known/host-meta* https://${host}{uri} permanent
          redir /.well-known/webfinger* https://${host}{uri} permanent
          redir /.well-known/nodeinfo*  https://${host}{uri} permanent
        '';

        services.caddy.virtualHosts."${host}" = {
          logFormat = "output discard";
          extraConfig = ''
            import common

            respond /metrics 404

            encode zstd gzip
            reverse_proxy * http://[::1]:${toString port} {
              flush_interval -1
            }
          '';
        };

        services.caddy.virtualHosts.":2020" = {
          logFormat = "output discard";
          extraConfig = ''
            encode zstd gzip
            reverse_proxy * http://127.0.0.1:${metricsPort}
          '';
        };
      };
  };
}
