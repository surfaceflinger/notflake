{ root, ... }: {
  den.aspects.jattelik.nixos =
    { config, ... }:
    let
      domain = "paste.blahaj.pl";
      addr = "[::1]:9595";
    in
    {
      age.secrets.wastebin.file = root + "/secrets/wastebin.age";
      systemd.services.wastebin.restartTriggers = [ config.age.secrets.wastebin.file ];

      services.wastebin = {
        enable = true;
        secretFile = config.age.secrets.wastebin.path;
        settings = {
          WASTEBIN_ADDRESS_PORT = addr;
          WASTEBIN_BASE_URL = "https://${domain}";
          WASTEBIN_MAX_BODY_SIZE = 5242880;
          WASTEBIN_MAX_PASTE_EXPIRATION = 31536000;
          WASTEBIN_THEME = "coldark";
          WASTEBIN_TITLE = ".: blahajbin :.";
        };
      };

      services.caddy.virtualHosts.${domain}.extraConfig = ''
        import common

        reverse_proxy http://${addr}
      '';
    };
}
