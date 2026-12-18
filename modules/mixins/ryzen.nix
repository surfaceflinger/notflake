{ den, inputs, ... }: {
  den.aspects.ryzen = {
    includes = [ den.aspects.baremetal ];

    nixos = { config, ... }: {
      imports = [ "${inputs.nixos-hardware}/common/cpu/amd/pstate.nix" ];

      boot = {
        extraModulePackages = [ config.boot.kernelPackages.zenpower ];
        kernelModules = [
          "kvm-amd"
          "zenpower"
        ];
        blacklistedKernelModules = [ "k10temp" ];
      };

      services.hardware.openrgb.motherboard = "amd";
    };
  };
}
