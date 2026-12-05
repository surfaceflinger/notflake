{
  config,
  inputs,
  lib,
  nixosModules,
  ...
}:
{
  imports = [
    "${inputs.nixos-hardware.result}/common/cpu/intel/haswell"
    "${inputs.nixos-hardware.result}/common/pc"
    "${inputs.nixos-hardware.result}/common/pc/ssd"
    inputs.xkomhotshot.result.nixosModules.default
    ./media.nix
    ../../modules/nixos/desktop-env/mdns.nix
    ./monero.nix
    nixosModules.common
    nixosModules.mixin-intel
    nixosModules.mixin-secureboot
    nixosModules.mixin-telemetry
    nixosModules.mixin-virtualisation
    nixosModules.mixin-www
    nixosModules.server
    nixosModules.tower
    nixosModules.user-nat
    ./observability
    ./storage.nix
  ];

  boot.initrd.availableKernelModules = [
    "ahci"
    "ehci_pci"
    "sd_mod"
    "sr_mod"
    "usbhid"
    "usb_storage"
    "xhci_pci"
  ];

  systemd.network.networks."10-eth-dhcp" = {
    ipv6AcceptRAConfig.UseAutonomousPrefix = false;
    networkConfig.IPv6AcceptRA = lib.mkForce true;
  };

  age.secrets.xkomhotshot.file = ../../secrets/xkomhotshot.age;
  services.xkomhotshot = {
    enable = true;
    environmentFile = config.age.secrets.xkomhotshot.path;
  };

  # expose lan printer over tailscale
  services.caddy.virtualHosts.":631".extraConfig = ''
    reverse_proxy BRN3C2AF400C594.lan:631
  '';

  # fix building
  nix-mineral.settings.system.multilib = true;
}
