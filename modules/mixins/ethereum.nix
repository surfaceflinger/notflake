{ inputs, ... }: {
  den.aspects.ethereum = {
    node.nixos = { lib, pkgs, ... }: {
      imports = [ inputs.ethereum-nix.nixosModules.default ];

      # ethereum.nix's openFirewall also exposes 8545/8546/8551; open only erigon/caplin p2p and torrent ports
      networking.firewall = {
        allowedTCPPorts = [
          30303
          4001
          42069
        ];
        allowedUDPPorts = [
          30303
          4000
          4002
          42069
        ];
      };

      # erigon uses io_uring and relies on overcommit for its db mappings
      boot.kernel.sysctl."vm.overcommit_memory" = 1;
      nix-mineral.settings.kernel.io-uring = true;

      systemd.services.erigon-mainnet.wantedBy = lib.mkForce [ ];

      services.ethereum.erigon.mainnet = {
        enable = true;
        package =
          inputs.ethereum-nix.packages.${pkgs.stdenv.hostPlatform.system}.erigon.overrideAttrs
            (old: {
              patches = (old.patches or [ ]) ++ [
                ./erigon-dual-stack.patch
                ./erigon-dht-pex.patch
              ];
            });

        settings = {
          chain = "mainnet";
          "prune.mode" = "minimal";
          "txpool.disable" = true;

          nat = "stun";

          http = true;
          # wildcard, but firewall only trusts loopback and tailscale0
          "http.addr" = "0.0.0.0";
          "http.port" = 8545;
          "http.api" = [
            "eth"
            "erigon"
            "net"
            "web3"
            "debug"
            "trace"
            "ots"
          ];
          ws = true;
          "ws.port" = 8546;

          "rpc.blockrange.limit" = 0;
          "rpc.logs.maxresults" = 0;
          "rpc.gascap" = 500000000;
          "rpc.returndata.limit" = 10000000;
          "rpc.gethcompat" = true;
        };
      };
    };

    development.homeManager = { pkgs, ... }: {
      home.packages = [ pkgs.foundry ];

      # foundry traces otherwise query openchain/sourcify/etherscan automatically
      home.sessionVariables.FOUNDRY_TRACING_EXTERNAL_IDENTIFICATION_TIMEOUT = "0";
    };
  };
}
