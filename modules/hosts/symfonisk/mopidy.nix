{
  den.aspects.symfonisk.nixos = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.wiremix ];
    security.rtkit.enable = true;
    services.pipewire = {
      alsa.enable = true;
      enable = true;
      pulse.enable = true;
      socketActivation = false;
      systemWide = true;
    };
    systemd.services = {
      pipewire-pulse.wantedBy = [ "default.target" ];
      pipewire.wantedBy = [ "default.target" ];
    };

    networking.firewall.allowedTCPPorts = [ 8989 ]; # tidal login uses a separate http server
    services.mopidy = {
      enable = true;
      extensionPackages = [
        pkgs.mopidy-iris
        pkgs.mopidy-tidal
      ];
      settings.http = {
        default_app = "iris";
        # only caddy's https endpoint is reachable from the lan
        zeroconf = "";
      };
    };
    users.groups.pipewire.members = [
      "mopidy"
      "nat"
    ];

    services.caddy = {
      openFirewall = true;
      virtualHosts."symfonisk:443, symfonisk.local:443".extraConfig = ''
        import common
        tls internal
        reverse_proxy 127.0.0.1:6680
      '';
    };
  };
}
