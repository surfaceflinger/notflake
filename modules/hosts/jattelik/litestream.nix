{ root, ... }: {
  den.aspects.jattelik.nixos =
    { config, lib, ... }:
    let
      bucket = "jattelik-litestream-qxhvhtiw.s3.fr-par.scw.cloud";
      db = name: path: {
        inherit path;
        replica.url = "s3://${bucket}/${name}";
      };
    in
    {
      age.secrets.litestream-jattelik.file = root + "/secrets/litestream-jattelik.age";
      systemd.services.litestream = {
        restartTriggers = [ config.age.secrets.litestream-jattelik.file ];
        # needs read access to sqlite dbs owned by multiple service users
        serviceConfig.User = lib.mkForce "root";
      };

      services.litestream = {
        enable = true;
        environmentFile = config.age.secrets.litestream-jattelik.path;
        settings.dbs = [
          (db "gotosocial" config.services.gotosocial.settings.db-address)
          (db "wastebin" "/var/lib/private/wastebin/sqlite3.db")
          (db "vaultwarden" "/var/lib/vaultwarden/db.sqlite3")
          (db "soju" "/var/lib/private/soju/soju.db")
        ];
      };
    };
}
