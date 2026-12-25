{
  den,
  inputs,
  self,
  ...
}:
{
  imports = [ inputs.den.flakeOutputs.checks ];

  den.aspects.tests.checks = { pkgs, ... }: {
    inherit (self.packages.${pkgs.stdenv.hostPlatform.system})
      cpp-mcp
      grafana-dashboards
      minidlna-patched
      swift-backup
      ;
  };
  den.schema.flake-system.includes = [ den.aspects.tests ];
}
