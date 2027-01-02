{ inputs, ... }: {
  den.aspects.core.nixos =
    { lib, pkgs, ... }:
    let
      nixPath = [ "nixpkgs=/run/current-system/nixpkgs" ];
    in
    {
      imports = [
        "${inputs.srvos}/shared/mixins/trusted-nix-caches.nix"
        inputs.nix-index-database.nixosModules.nix-index
      ];

      programs.tack.enable = true;

      # the full database costs ~180 MiB
      programs.nix-index.package =
        inputs.nix-index-database.packages.${pkgs.stdenv.hostPlatform.system}.nix-index-with-small-db;

      nix = {
        inherit nixPath;
        channel.enable = false;
        package = pkgs.nixVersions.latest;
        settings = {
          allowed-users = [ "@users" ];
          auto-allocate-uids = true;
          nix-path = nixPath;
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
          extra-substituters = [ "https://surfaceflinger-notflake.cachix.org" ];
          extra-trusted-public-keys = [
            "surfaceflinger-notflake.cachix.org-1:AaQ6TyiC0jI4Acg4EexZMDGfa0b7EXsqQq1h3gmTyzM="
          ];
        };
        gc = {
          automatic = true;
          dates = "weekly";
          options = "--delete-older-than 7d";
        };
      };

      system.systemBuilderCommands = ''
        ln -s "${inputs.nixpkgs.outPath}" "$out/nixpkgs"
      '';

      system.stateVersion = "26.11";
    };
}
