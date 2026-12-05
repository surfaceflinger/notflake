{ lib, ... }: {
  imports = [ ./node.nix ];

  services.prometheus.exporters = {
    chrony.enable = true;
    smartctl.enable = lib.mkDefault true;
    zfs.enable = true;
  };
}
