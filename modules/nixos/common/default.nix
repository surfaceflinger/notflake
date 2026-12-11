{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./agenix.nix
    ./boot.nix
    ./chrony.nix
    ./documentation.nix
    ./hardening.nix
    inputs.home-manager.result.nixosModules.default
    inputs.nixos-core.result.nixosModules.default
    ./memory.nix
    ./mounts.nix
    ./nano.nix
    ./networking.nix
    ./nix.nix
    ./regional.nix
    ./run0.nix
    ./system-packages.nix
    ./zfs.nix
    ./zsh.nix
  ];

  boot.kernelPackages = lib.mkDefault pkgs.linuxPackages;

  system.nixos-core.enable = true;

  # override srvos
  programs.vim.defaultEditor = false;

  systemd.tmpfiles.rules = [ "R /var/lib/cloud" ];
  services.cloud-init.settings.random_seed.file = "/dev/null";

  hardware.rasdaemon.enable = true;

  services.openssh.enable = true;

  programs.git = {
    enable = true;
    lfs.enable = true;
  };

  home-manager = {
    backupFileExtension = "backup";
    useGlobalPkgs = true;
    extraSpecialArgs = { inherit inputs; };
  };
}
