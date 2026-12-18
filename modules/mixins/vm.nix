{
  den.aspects.vm.nixos = { modulesPath, ... }: {
    imports = [ "${modulesPath}/profiles/qemu-guest.nix" ];

    services.prometheus.exporters.smartctl.enable = false;
  };
}
