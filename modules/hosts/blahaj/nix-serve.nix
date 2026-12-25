{
  den.aspects.blahaj.nixos = { config, pkgs, ... }: {
    networking.firewall.allowedTCPPorts = [ 30909 ];
    services.nix-serve = {
      enable = true;
      package = pkgs.nix-serve-ng;
      bindAddress = "127.0.0.1";
      port = 30908;
    };
    services.caddy.virtualHosts.":30909".extraConfig = ''
      encode /nar/* zstd gzip {
        minimum_length 1
      }
      reverse_proxy ${config.services.nix-serve.bindAddress}:${toString config.services.nix-serve.port}
    '';
  };
}
