{
  den.aspects.networkmanager.nixos = { pkgs, ... }: {
    networking.useNetworkd = false;
    networking.networkmanager = {
      enable = true;
      plugins = [ pkgs.networkmanager-openvpn ];
      wifi.backend = "iwd";
    };
    hardware.usb-modeswitch.enable = true;
  };
}
