{
  den.hosts.x86_64-linux.symfonisk.users.nat = { };

  den.aspects.symfonisk.nixos = {
    imports = [ ../../hosts/symfonisk/configuration.nix ];
  };
}
