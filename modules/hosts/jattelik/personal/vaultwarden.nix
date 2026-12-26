{ root, ... }: {
  den.aspects.jattelik.nixos =
    { config, ... }:
    let
      domain = "vault.nekopon.pl";
      port = 9500;
    in
    {
      age.secrets.vaultwarden.file = root + "/secrets/vaultwarden.age";
      systemd.services.vaultwarden.restartTriggers = [ config.age.secrets.vaultwarden.file ];

      services.vaultwarden = {
        enable = true;
        environmentFile = config.age.secrets.vaultwarden.path;
        config = {
          SMTP_FROM_NAME = "nat's vaultwarden";
          INVITATION_ORG_NAME = "nat's vaultwarden";
          SIGNUPS_ALLOWED = false;
          USER_ATTACHMENT_LIMIT = 1048576;
          ORG_ATTACHMENT_LIMIT = 1048576;
          DOMAIN = "https://${domain}";
          EMERGENCY_ACCESS_ALLOWED = false;
          SHOW_PASSWORD_HINT = false;
          ROCKET_ADDRESS = "::1";
          ROCKET_PORT = port;
          PUSH_ENABLED = true;
          SMTP_HOST = "smtp.postmarkapp.com";
          SMTP_FROM = "root@${domain}";
          EXPERIMENTAL_CLIENT_FEATURE_FLAGS = "content-script-ipc-channel-framework,enable-basic-auth-response,innovation-sprint-shared-unlock-part-2,p384-passkeys,pm-32009-new-item-types,pm-34171-card-scanner,pm-35928-premium-user-health-reports,pm-5594-safari-account-switching,ssh-ecdsa";
        };
      };

      services.caddy.virtualHosts.${domain} = {
        logFormat = "output discard";
        extraConfig = ''
          import common

          header {
            X-XSS-Protection "0"
            X-Frame-Options "SAMEORIGIN"
            X-Robots-Tag "noindex, nofollow"
            X-Content-Type-Options "nosniff"
            -Server
            -X-Powered-By
            -Last-Modified
          }

          reverse_proxy [::1]:${toString port} {
            header_up X-Real-IP {remote_host}
          }
        '';
      };
    };
}
