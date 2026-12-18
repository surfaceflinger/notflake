{
  den.aspects.core.nixos = { pkgs, ... }: {
    services.chrony = {
      enable = true;
      # nixpkgs emits `pool` for any name containing "pool", so ntppool1 stays in extraConfig
      servers = [
        "time.cloudflare.com"
        "nts.netnod.se"
        "ptbtime1.ptb.de"
        "time.dfm.dk"
        "time.cifelli.xyz"
      ];
      enableNTS = true;
      enableRTCTrimming = false;
      extraFlags = [
        "-F 1"
        "-r"
      ];
      extraConfig = ''
        server ntppool1.time.nl iburst nts

        minsources 3
        authselectmode require

        # EF
        dscp 46

        dumpdir /var/lib/chrony
        leapseclist ${pkgs.tzdata}/share/zoneinfo/leap-seconds.list

        rtcsync

        cmdport 0

        noclientlog
      '';
    };
  };
}
