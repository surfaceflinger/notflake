let
  allPins = import ./.tack { };
  declared =
    builtins.attrNames
      (builtins.fromJSON (builtins.readFile ./.tack/pins.lock.json))."$declared";
  pins = builtins.listToAttrs (
    map (name: {
      inherit name;
      value = allPins.${name};
    }) declared
  );
  inputs = pins // {
    inherit self;
  };

  outputs =
    (pins.nixpkgs.lib.evalModules {
      modules = [ (pins.import-tree ./den) ];
      specialArgs = { inherit inputs self; };
    }).config.flake;

  self = outputs;
in
outputs
