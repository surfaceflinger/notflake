{ inputs, ... }: {
  den.aspects.core.nixos = { lib, pkgs, ... }: {
    imports = [ inputs.nix-mineral.nixosModules.nix-mineral ];

    # nix-mineral and systemd set conflicting defaults for core_pattern
    systemd.coredump.enable = false;
    boot.kernel.sysctl."kernel.core_pattern" = lib.mkForce "|${lib.getExe' pkgs.coreutils "false"}";

    nix-mineral = {
      enable = true;
      preset = "maximum";
      kernel-modules = {
        load = true;
        disable.unused-filesystems = false;
      };
      settings = {
        debug.debugfs = true;
        etc.harden-gitconfig = false;
        system = {
          proc-mem-force = "ptrace";
          yama = "relaxed";
        };
        network = {
          icmp.ignore-all = false;
          ip-forwarding = true;
          max-addresses = false;
          rp-filter = false;
          tcp-sack = true;
        };
      };
      extras = {
        entropy.extra-latent-entropy = true;
        kernel.warn-panic = false;
        misc.ssh-hardening = true;
        network.tcp-window-scaling = true;
        system = {
          minimize-swapping = false;
          # opt out of preset "maximum"'s deprecated secure-chrony in favor of core/chrony.nix
          secure-chrony = null;
        };
      };
      filesystems = {
        special."/proc".options.hidepid = lib.mkForce false;
        normal = {
          "/home".options.bind = false;
          "/srv".enable = lib.mkForce false;
          "/var/log".options.bind = false;
        };
      };
    };

    boot.kernelParams = [
      "debugfs=on"
      "tsx=auto"
    ];

    environment.etc.machine-id.text = "b08dfa6083e7567a1921a715000001fb";
  };
}
