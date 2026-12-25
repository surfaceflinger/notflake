{
  den.aspects.core.nixos = { config, lib, ... }: {
    systemd.network.networks."99-ethernet-default-dhcp" =
      lib.mkIf (config.networking.useNetworkd && config.networking.useDHCP)
        {
          networkConfig = {
            Domains = [ "~lan" ];
            IPv4Forwarding = true;
            IPv6Forwarding = true;
          };
          dhcpV6Config.WithoutRA = "solicit";
        };

    networking.nameservers = [
      "149.112.112.11#dns11.quad9.net"
      "2620:fe::11#dns11.quad9.net"
      "2620:fe::fe:11#dns11.quad9.net"
      "9.9.9.11#dns11.quad9.net"
    ];

    services.resolved = {
      enable = true;
      settings.Resolve = {
        DNSOverTLS = "opportunistic";
        DNSSEC = "false"; # true causes resolves to fail way too often
        LLMNR = "false";
        MulticastDNS = "false";
      };
    };

    networking.nftables.enable = true;

    programs.trippy.enable = true;
    security.wrappers.trip = {
      group = lib.mkForce "wheel";
      permissions = "0510";
    };

    boot.kernel.sysctl = {
      "net.ipv4.tcp_congestion_control" = lib.mkForce "bbr";

      # avoid startup races for services binding to vpn addresses
      "net.ipv4.ip_nonlocal_bind" = 1;
      "net.ipv6.ip_nonlocal_bind" = 1;

      "net.ipv4.tcp_keepalive_time" = 120;
      "net.ipv4.tcp_keepalive_intvl" = 30;
      "net.ipv4.tcp_keepalive_probes" = 4;

      "net.ipv4.tcp_mtu_probing" = 1;

      "net.core.netdev_max_backlog" = 250000;
      "net.core.rmem_default" = 26214400;
      "net.core.rmem_max" = 26214400;
      "net.core.wmem_default" = 26214400;
      "net.core.wmem_max" = 26214400;
      "net.ipv4.ip_local_port_range" = "1024 65535";
      "net.ipv4.tcp_ecn" = 2;
      "net.ipv4.tcp_fastopen" = 3;
      "net.ipv4.tcp_notsent_lowat" = 131072;
      "net.ipv4.tcp_rmem" = "4096	1000000	16000000";
      "net.ipv4.tcp_wmem" = "4096	1000000	16000000";
    };
  };
}
