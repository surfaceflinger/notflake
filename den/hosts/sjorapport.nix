{
  den.hosts.x86_64-linux.sjorapport.users.nat = { };

  den.aspects.sjorapport = {
    nixos = {
      imports = [ ../../hosts/sjorapport/configuration.nix ];
    };
    provides.to-users.homeManager = {
      imports = [ ../../hosts/sjorapport/niri.nix ];
    };
  };
}
