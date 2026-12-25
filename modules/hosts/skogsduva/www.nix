{ root, self, ... }: {
  den.aspects.skogsduva.nixos = { config, pkgs, ... }: {
    age.secrets.caddy-desec-skogsduva.file = root + "/secrets/caddy-desec-skogsduva.age";
    systemd.services.caddy.restartTriggers = [ config.age.secrets.caddy-desec-skogsduva.file ];

    services.caddy = {
      environmentFile = config.age.secrets.caddy-desec-skogsduva.path;
      package = self.packages.${pkgs.stdenv.hostPlatform.system}.caddy-desec;
      globalConfig = ''
        cert_issuer acme https://acme-v02.api.letsencrypt.org/directory {
          profile shortlived
          dns desec {
            token {env.DESEC_API_TOKEN}
          }
          propagation_delay 10m
        }
      '';
    };
  };
}
