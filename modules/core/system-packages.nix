{
  den.aspects.core.nixos = { config, pkgs, ... }: {
    programs.tack.enable = true;

    environment.systemPackages = with pkgs; [
      # cli/tui tools
      _7zz
      abduco
      aria2
      bat
      deadnix
      file
      jaq
      lurk
      magic-wormhole-rs
      ncdu
      nixfmt
      pv
      rage
      ripgrep
      shellcheck
      statix
      tealdeer
      tre-command
      uutils-acl
      uutils-coreutils-noprefix
      uutils-findutils
      uutils-login
      uutils-util-linux
      (writeScriptBin "7z" ''exec 7zz "$@"'')
      (writeScriptBin "jq" ''exec jaq "$@"'')
      (writeScriptBin "yq" ''exec jaq --from yaml --to yaml "$@"'')

      # system utilities
      bottom
      config.boot.kernelPackages.cpupower
      cyme
      e2fsprogs.bin
      pciutils
      procs
      systemctl-tui

      # network
      doggo
      goaccess
      rdap
      speedtest-go
      trippy
    ];
  };
}
