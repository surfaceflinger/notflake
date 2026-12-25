{ inputs, ... }: {
  den.aspects.core.nixos = { lib, pkgs, ... }: {
    imports = [ inputs.nixos-core.nixosModules.default ];

    boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_7_3;

    system.nixos-core.enable = true;

    # override srvos
    programs.vim.defaultEditor = false;

    hardware.rasdaemon.enable = true;

    programs.git.enable = true;

    home-manager = {
      backupFileExtension = "backup";
      useGlobalPkgs = true;
      useUserPackages = true;
    };
  };
}
