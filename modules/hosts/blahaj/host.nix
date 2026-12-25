{
  den,
  inputs,
  self,
  ...
}:
{
  den.hosts.x86_64-linux.blahaj.users.nat = { };

  den.aspects.blahaj = {
    includes = [
      den.aspects.desktop
      den.aspects.gaming
      den.aspects.niri
      den.aspects.ryzen
      den.aspects.secureboot
      den.aspects.telemetry
      den.aspects.tower
      den.aspects.tpm20
      den.aspects.virtualisation
      den.aspects.www
    ];

    nixos = { pkgs, ... }: {
      imports = [
        "${inputs.nixos-hardware}/common/gpu/amd"
        "${inputs.nixos-hardware}/common/pc"
        "${inputs.nixos-hardware}/common/pc/ssd"
      ];

      boot = {
        kernelModules = [ "nct6775" ];
        initrd.availableKernelModules = [
          "ahci"
          "nvme"
          "sd_mod"
          "usbhid"
          "xhci_pci"
        ];
        extraModprobeConfig = ''
          options iwlmvm  power_scheme=1
          options iwlwifi power_save=0
        '';
      };

      services.fwupd.enable = true;

      services.hardware.openrgb.enable = true;

      programs.gpu-screen-recorder.gtk.enable = true;
      environment.systemPackages = [ self.packages.${pkgs.stdenv.hostPlatform.system}.bigmoeonedge ];
    };

    provides.nat.homeManager = {
      imports = [ inputs.tgexpiry.homeModules.tgexpiry ];

      services.tgexpiry.enable = true;
    };
  };
}
