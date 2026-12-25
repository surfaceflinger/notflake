{ inputs, ... }: { den.aspects.server.nixos.imports = [ "${inputs.srvos}/nixos/server" ]; }
