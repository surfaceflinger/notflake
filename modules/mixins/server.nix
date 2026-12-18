{ inputs, ... }: {
  den.aspects.server.nixos = {
    imports = [ "${inputs.srvos}/nixos/server" ];

    services.prometheus.exporters.node.enabledCollectors = [
      "processes"
      "systemd"
    ];
  };
}
