let
  inputs =
    builtins.intersectAttrs (builtins.fromJSON (builtins.readFile ./.tack/pins.lock.json))."$declared"
      (import ./.tack);
  self =
    (inputs.nixpkgs.lib.evalModules {
      modules = [ (inputs.import-tree ./modules) ];
      specialArgs = {
        inherit inputs self;
        root = ./.;
      };
    }).config.flake;
in
self
