{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    "${inputs.srvos.result}/shared/mixins/trusted-nix-caches.nix"
    inputs.chaotic-nyx.result.nixosModules.nyx-cache
  ];

  nix = {
    channel.enable = false;
    nixPath = [ "nixpkgs=flake:nixpkgs" ];
    package = pkgs.nixVersions.latest;
    registry.nixpkgs.to = {
      type = "path";
      path = inputs.nixpkgs.src;
    };
    settings = {
      allowed-users = [ "@users" ];
      auto-allocate-uids = true;
      nix-path = lib.mkForce [ "nixpkgs=flake:nixpkgs" ];
      use-cgroups = true;
      use-xdg-base-directories = true;
      http3 = true;
      experimental-features = lib.mkForce [
        "auto-allocate-uids"
        "cgroups"
        "flakes"
        "nix-command"
        "pipe-operators"
      ];
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
  };

  system.stateVersion = "26.11";
}
