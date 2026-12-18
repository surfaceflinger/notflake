{
  den.aspects.core.nixos =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      systemd.network.networks."10-eth-dhcp" =
        lib.mkIf (!(config.services.cloud-init.enable && config.services.cloud-init.network.enable))
          {
            matchConfig = {
              Type = "ether";
              # exclude virtual interfaces managed by vpns and hypervisors
              Driver = "!tun";
              Name = "!veth* !vnet*";
            };
            networkConfig = {
              DHCP = true;
              Domains = [ "~lan" ];
              IPv4Forwarding = true;
              IPv6AcceptRA = false;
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

      networking.firewall.trustedInterfaces = [ config.services.tailscale.interfaceName ];
      services.tailscale = {
        enable = true;
        openFirewall = true;
        useRoutingFeatures = "both";
        extraDaemonFlags = [ "--no-logs-no-support" ];
      };
      systemd.services.tailscaled.serviceConfig.Environment = [ "TS_DEBUG_FIREWALL_MODE=nftables" ];

      # https://github.com/tailscale/tailscale/issues/8223
      systemd.services.whytailscalewhy = {
        description = "Tailscale restart on resume";
        wantedBy = [ "post-resume.target" ];
        after = [ "post-resume.target" ];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${lib.getExe' pkgs.systemd "systemctl"} restart tailscaled.service";
        };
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
        "net.ipv4.tcp_adv_win_scale" = "-2";
        "net.ipv4.tcp_ecn" = 2;
        "net.ipv4.tcp_fastopen" = 3;
        "net.ipv4.tcp_notsent_lowat" = 131072;
        "net.ipv4.tcp_rmem" = "4096	1000000	16000000";
        "net.ipv4.tcp_wmem" = "4096	1000000	16000000";
      };
    };
}
