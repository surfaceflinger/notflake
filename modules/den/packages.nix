{
  den,
  inputs,
  root,
  ...
}:
let
  packageArgs = {
    cpp-mcp = {
      src = inputs.cpp-mcp-src;
    };
    cunny = {
      src = inputs.cunny;
    };
    grafana-dashboards = {
      remoteSources = {
        node-exporter-full = inputs.grafana-node-exporter-full;
        asus-openwrt-router = inputs.grafana-asus-openwrt-router;
        caddy = inputs.grafana-caddy;
      };
    };
    ponytail = {
      src = inputs.ponytail;
    };
    qt-agent-skills = {
      src = inputs.qt-agent-skills;
    };
    shiina-mayuri-cursor = { inherit (inputs) xcursor2svg; };
    telegram-theme = {
      src = inputs.catppuccin-telegram;
    };
  };
in
{
  imports = [ inputs.den.flakeOutputs.packages ];

  den.aspects.nixpkgs.nixos.nixpkgs = {
    config.allowUnfree = true;
    overlays = [ inputs.llm-agents.overlays.shared-nixpkgs ];
  };

  den.aspects.packages.packages =
    { pkgs, ... }:
    let
      basePkgs = import inputs.nixpkgs {
        system = pkgs.stdenv.hostPlatform.system;
        config.allowUnfree = true;
      };
      scope = basePkgs.lib.makeScope basePkgs.newScope (
        self:
        builtins.readDir (root + "/packages")
        |> basePkgs.lib.filterAttrs (_: type: type == "directory")
        |> builtins.mapAttrs (
          name: _: self.callPackage (root + "/packages/${name}") (packageArgs.${name} or { })
        )
      );
    in
    scope.packages scope;
  den.schema.flake-system.includes = [ den.aspects.packages ];
}
