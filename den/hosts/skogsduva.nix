{
  den.hosts.x86_64-linux.skogsduva.users.nat = { };

  den.aspects.skogsduva.nixos = {
    imports = [ ../../hosts/skogsduva/configuration.nix ];
  };
}
