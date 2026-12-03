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

  # override srvos changes
  programs.vim.defaultEditor = false;

  # configure cloud-init (enabled where needed)
  systemd.tmpfiles.rules = [ "R /var/lib/cloud" ];
  services.cloud-init.settings = {
    random_seed.file = "/dev/null";
  };

  # reliability, availability and serviceability
  hardware.rasdaemon.enable = true;

  # openssh everywhere
  services.openssh.enable = true;

  # git
  programs.git = {
    enable = true;
    lfs.enable = true;
  };

  # configure home-manager
  home-manager = {
    backupFileExtension = "backup";
    useGlobalPkgs = true; # don't create another instance of nixpkgs
    extraSpecialArgs = {
      inherit inputs; # forward the inputs
    };
  };
}
