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
      den.aspects.intel
      den.aspects.mdns
      den.aspects.secureboot
      den.aspects.server
      den.aspects.telemetry
      den.aspects.tower
      den.aspects.virtualisation
      den.aspects.www
    ];

    nixos = { config, ... }: {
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

      systemd.network.networks."99-ethernet-default-dhcp" = {
        ipv6AcceptRAConfig.UseAutonomousPrefix = false;
        networkConfig.IPv6AcceptRA = true;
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
