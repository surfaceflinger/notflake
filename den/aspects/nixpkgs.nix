{ inputs, ... }: {
  den.aspects.nixpkgs.nixos = {
    nixpkgs = {
      config.allowUnfree = true;
      overlays = [
        (import ../../overlay.nix)
        inputs.llm-agents.overlays.shared-nixpkgs
      ];
    };
  };
}
