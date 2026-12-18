{ inputs, root, ... }: {
  den.aspects.jattelik.nixos =
    { config, pkgs, ... }:
    let
      domain = "files.blahaj.pl";
      port = 3923;
    in
    {
      imports = [ inputs.copyparty.nixosModules.default ];

      age.secrets.copyparty-azsurv = {
        file = root + "/secrets/copyparty-azsurv.age";
        owner = "copyparty";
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
          e2d = true;
          e2dsa = true;
          e2ts = true;
          opds = true;
          xdev = true;
          xvol = true;
          no-zip = true;
          no-tarcmp = true;
          gsel = true;
        };
        volumes = {
          "/setool" = {
            path = "/srv/fileshare/setool";
            access = {
              r = "*";
            };
          };
          "/misc" = {
            path = "/srv/fileshare/misc";
            access = {
              r = "*";
            };
          };
          "/misc/AzerothSurvivors" = {
            path = "/srv/fileshare/misc/AzerothSurvivors";
            access = {
              r = "*";
              rwmd = "azsurv";
            };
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
