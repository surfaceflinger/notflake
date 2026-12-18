{
  den.aspects.secureboot.nixos = { pkgs, ... }: {
    boot.loader.limine = {
      enableEditor = false;

      secureBoot = {
        enable = true;
        autoGenerateKeys = true;
      };

      # PCR 8/9 measurements of cmdline, kernel, initrd and limine.conf
      extraConfig = "measured_boot: yes";
    };

    environment.systemPackages = [ pkgs.sbctl ];
  };
}
