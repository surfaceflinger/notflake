{ self, ... }:
let
  videos = "/vol/ikea/Media/Videos";
  lan = [
    "wlan0"
    "enp4s0"
  ];
in
{
  den.aspects.blahaj = {
    nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      {
        services.minidlna = {
          enable = true;
          package = self.packages.${pkgs.stdenv.hostPlatform.system}.minidlna-patched;
          settings = {
            network_interface = lib.concatStringsSep "," lan;
            inotify = "yes";
            media_dir = [ "V,${videos}/" ];
          };
        };
        systemd.services.minidlna.serviceConfig = {
          Restart = "on-failure";
          RestartSec = "5s";
        };
        networking.firewall.interfaces = lib.genAttrs lan (_: {
          allowedTCPPorts = [
            config.services.minidlna.settings.port
            9090
          ];
          allowedUDPPorts = [ 1900 ];
        });

        services.caddy.virtualHosts.":9090".extraConfig = ''
          root * ${videos}/
          file_server browse
        '';

        # allow caddy and minidlna to read media files when the pool is mounted
        systemd.tmpfiles.rules = [
          "z /vol/ikea 0755 nat root - -"
          "z /vol/ikea/Media 0755 nat root - -"
          "z ${videos} 0755 nat root - -"
        ];
      };

    # the external pool is not always mounted
    provides.nat.homeManager.systemd.user.services.rtorrent.Service.ReadWritePaths = [
      "-/vol/ikea/Other"
      "-/vol/ikea/Media/Music/DL"
      "-${videos}/Anime"
      "-${videos}/Other"
    ];
  };
}
