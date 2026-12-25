{
  den.aspects.www.nixos = {
    services.caddy = {
      enable = true;
      email = "ssl@nekopon.pl";
      enableReload = false;
      globalConfig = "admin off";
      extraConfig = ''
        (common) {
          tls {
            protocols tls1.3
          }

          header {
            ?Permissions-Policy interest-cohort=()
            >Strict-Transport-Security "max-age=31536000; includeSubDomains; preload"
            ?X-Content-Type-Options nosniff
            ?X-Frame-Options DENY
          }
        }
      '';
    };
  };
}
