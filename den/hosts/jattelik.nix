{
  den.hosts.aarch64-linux.jattelik.users.nat = { };

  den.aspects.jattelik.nixos = {
    imports = [ ../../hosts/jattelik/configuration.nix ];
  };
}
