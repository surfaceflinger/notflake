{
  den.aspects.desktop.nixos = {
    nix-mineral = {
      settings = {
        kernel = {
          cpu-mitigations = "smt-on";
          pti = false;
          slab-debug = false;
        };
        system.multilib = true;
      };
      filesystems.normal = {
        "/home".options.noexec = false;
        "/tmp".options.noexec = false;
      };
    };
  };
}
