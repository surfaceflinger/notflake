{
  den,
  inputs,
  root,
  ...
}:
{
  den.hosts.x86_64-linux.skogsduva.users.nat = { };

  den.aspects.skogsduva = {
    includes = [
      den.aspects.mdns
      den.aspects.intel
      den.aspects.secureboot
      den.aspects.telemetry
      den.aspects.virtualisation
      den.aspects.www
      den.aspects.server
      den.aspects.tower
    ];

    nixos = { config, lib, ... }: {
      imports = [
        "${inputs.nixos-hardware}/common/cpu/intel/haswell"
        "${inputs.nixos-hardware}/common/pc"
        "${inputs.nixos-hardware}/common/pc/ssd"
        inputs.xkomhotshot.nixosModules.default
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

      age.secrets.xkomhotshot.file = root + "/secrets/xkomhotshot.age";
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
    };
  };
}
