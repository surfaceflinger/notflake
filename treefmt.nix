_: {
  projectRootFile = "default.nix";
  programs = {
    nixfmt = {
      enable = true;
      strict = true;
    };
    deadnix.enable = true;
    statix.enable = true;
    ruff-format.enable = true;
    shellcheck.enable = true;
  };
  settings.excludes = [ ".tack/**" ];
}
