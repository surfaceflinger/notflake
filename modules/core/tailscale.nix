{
  den.aspects.core.nixos = { config, ... }: {
    networking.firewall.trustedInterfaces = [ config.services.tailscale.interfaceName ];
    services.tailscale = {
      enable = true;
      openFirewall = true;
      useRoutingFeatures = "both";
      disableUpstreamLogging = true;
    };
    systemd.services.tailscaled.serviceConfig.Environment = [ "TS_DEBUG_FIREWALL_MODE=nftables" ];

    # https://github.com/tailscale/tailscale/issues/8223
    powerManagement.resumeCommands = "systemctl restart tailscaled.service";
  };
}
