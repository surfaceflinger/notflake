{ inputs, root, ... }: {
  den.aspects.jattelik.nixos =
    { config, pkgs, ... }:
    let
      domain = "files.blahaj.pl";
      port = 3923;
      shareDir = "/srv/fileshare";
    in
    {
      imports = [ inputs.copyparty.nixosModules.default ];

      age.secrets.copyparty-azsurv = {
        file = root + "/secrets/copyparty-azsurv.age";
        owner = "copyparty";
      };
      systemd.services.copyparty = {
        restartTriggers = [ config.age.secrets.copyparty-azsurv.file ];
        # tmpfiles also creates the share directories on tmpfs if the native zfs mount fails
        unitConfig.AssertPathIsMountPoint = shareDir;
      };

      services.copyparty = {
        enable = true;

        package = pkgs.copyparty.override {
          ffmpeg = pkgs.ffmpeg-headless;
          withCertgen = false;
          withFTP = false;
          withZeroMQ = false;
        };

        settings = {
          i = "::1";
          name = domain;
          p = [ port ];
          rproxy = 1;
          http-only = true;
          reflink = true;
          e2dsa = true;
          e2ts = true;
          opds = true;
          xdev = true;
          xvol = true;
          no-zip = true;
          gsel = true;
        };
        volumes =
          builtins.mapAttrs
            (name: access: {
              path = "${shareDir}${name}";
              inherit access;
            })
            {
              "/setool".r = "*";
              "/misc".r = "*";
              "/misc/AzerothSurvivors" = {
                r = "*";
                rwmd = "azsurv";
              };
            };
        accounts = {
          azsurv.passwordFile = config.age.secrets.copyparty-azsurv.path;
        };
      };

      services.caddy.virtualHosts.${domain}.extraConfig = ''
        import common

        reverse_proxy http://[::1]:${toString port}
      '';
    };
}
