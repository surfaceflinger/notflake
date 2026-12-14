{
  den,
  inputs,
  lib,
  ...
}:
{
  options.flake.den.sh = lib.mkOption {
    description = "Den shell with nh wrappers for each host";
    default = den.lib.nh.denShell { fromFlake = false; } (import inputs.nixpkgs { });
  };
}
