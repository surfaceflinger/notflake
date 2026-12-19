{ inputs, ... }: {
  den.aspects.core.nixos = { lib, pkgs, ... }: {
    imports = [ "${inputs.srvos}/shared/mixins/trusted-nix-caches.nix" ];

    nix = {
      channel.enable = false;
      nixPath = [ "nixpkgs=/run/current-system/nixpkgs" ];
      package = pkgs.nixVersions.latest;
      registry.nixpkgs.to = {
        type = "path";
        path = inputs.nixpkgs.outPath;
      };
      settings = {
        allowed-users = [ "@users" ];
        auto-allocate-uids = true;
        nix-path = lib.mkForce [ "nixpkgs=/run/current-system/nixpkgs" ];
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

    system.systemBuilderCommands = ''
      ln -s "${inputs.nixpkgs.outPath}" "$out/nixpkgs"
    '';

    system.stateVersion = "26.11";
  };
}
