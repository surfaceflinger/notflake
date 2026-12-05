{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  # the cachyos kernels and zfs modules are x86_64 only
  useCachyos = pkgs.stdenv.hostPlatform.isx86_64;
in
{
  imports = [
    ./agenix.nix
    ./boot.nix
    ./chrony.nix
    ./documentation.nix
    ./hardening.nix
    inputs.home-manager.result.nixosModules.default
    inputs.chaotic-nyx.result.nixosModules.nyx-overlay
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

  boot.kernelPackages = lib.mkDefault (
    if useCachyos then pkgs.linuxPackages_cachyos-server else pkgs.linuxPackages
  );
  boot.zfs.package = lib.mkDefault (if useCachyos then pkgs.zfs_cachyos else pkgs.zfs);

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
