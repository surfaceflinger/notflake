{ inputs, ... }: {
  den.aspects.core.nixos = {
    imports = [ inputs.nixos-core.nixosModules.default ];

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
