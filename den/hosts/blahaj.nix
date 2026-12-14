{
  den.hosts.x86_64-linux.blahaj.users.nat = { };

  den.aspects.blahaj = {
    nixos = {
      imports = [ ../../hosts/blahaj/configuration.nix ];
    };
    provides.to-users.homeManager = {
      imports = [ ../../hosts/blahaj/niri.nix ];
    };
  };
}
