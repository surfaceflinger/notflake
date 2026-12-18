{ inputs, ... }: {
  den.aspects.core.nixos = {
    imports = [ "${inputs.agenix}/modules/age.nix" ];
    fileSystems."/etc/ssh".neededForBoot = true; # needed for tmpfs as root
  };
}
