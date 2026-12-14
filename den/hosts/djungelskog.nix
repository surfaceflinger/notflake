{
  den.hosts.x86_64-linux.djungelskog.users.nat = { };

  den.aspects.djungelskog = {
    nixos = {
      imports = [ ../../hosts/djungelskog/configuration.nix ];
    };
    provides.to-users.homeManager = {
      imports = [ ../../hosts/djungelskog/niri.nix ];
    };
  };
}
