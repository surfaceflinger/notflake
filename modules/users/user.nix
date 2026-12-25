{ inputs, ... }: {
  den.aspects.user.homeManager = {
    imports = [ inputs.dont-track-me.homeManagerModules.default ];

    home.stateVersion = "26.11";

    dont-track-me = {
      enable = true;
      enableAll = true;
    };

    # hashicorp tools (packer) phone home through checkpoint
    home.sessionVariables.CHECKPOINT_DISABLE = "1";

    nix.gc = {
      automatic = true;
      dates = "weekly";
      randomizedDelaySec = "10min";
      options = "--delete-older-than 7d";
    };
  };
}
