{ root, self, ... }: {
  den.aspects.jattelik.nixos = { config, pkgs, ... }: {
    age.secrets.caddy-desec-jattelik.file = root + "/secrets/caddy-desec-jattelik.age";

    services.caddy = {
      environmentFile = config.age.secrets.caddy-desec-jattelik.path;
      package = self.packages.${pkgs.stdenv.hostPlatform.system}.caddy-desec;
      globalConfig = ''
        dns desec {
          token {env.DESEC_API_TOKEN}
        }
        cert_issuer acme https://acme-v02.api.letsencrypt.org/directory {
          profile shortlived
          dns
          propagation_delay 10m
        }
        ech ech.natalia.ovh
      '';
      virtualHosts."www.natalia.ovh, www.nekopon.pl, www.blahaj.pl".extraConfig = ''
        import common

        redir https://{labels.1}.{labels.0}{uri}
      '';
      virtualHosts."natalia.ovh".extraConfig = ''
        import common

        redir https://nekopon.pl
      '';
      virtualHosts."nekopon.pl".extraConfig = ''
        import common

        route {
          header Content-Security-Policy "default-src 'self'; font-src fonts.gstatic.com; style-src 'self' fonts.googleapis.com; object-src 'none'"
          rewrite * /nekopon.pl{uri}
          reverse_proxy https://surfaceflinger.github.io { header_up Host {upstream_hostport} }
        }
      '';
    };
  };
}
