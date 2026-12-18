{ inputs, ... }: {
  den.aspects.core.nixos = { lib, pkgs, ... }: {
    imports = [ inputs.nixos-core.nixosModules.default ];

    boot.kernelPackages = lib.mkDefault pkgs.linuxPackages;

    system.nixos-core.enable = true;

    # override srvos
    programs.vim.defaultEditor = false;

    systemd.tmpfiles.rules = [ "R /var/lib/cloud" ];
    services.cloud-init.settings.random_seed.file = "/dev/null";

    hardware.rasdaemon.enable = true;

    programs.git = {
      enable = true;
      lfs.enable = true;
    };

    home-manager = {
      backupFileExtension = "backup";
      useGlobalPkgs = true;
    };
  };
}
