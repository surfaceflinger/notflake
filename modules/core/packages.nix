{
  den.aspects.core.nixos = { config, pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      # cli/tui tools
      _7zz
      abduco
      aria2
      bat
      file
      jaq
      lurk
      magic-wormhole-rs
      ncdu
      pv
      rage
      ripgrep
      rom
      tealdeer
      tre-command
      uutils-acl
      uutils-coreutils-noprefix
      uutils-findutils
      uutils-login
      uutils-util-linux
      (writeShellScriptBin "7z" ''exec ${lib.getExe _7zz} "$@"'')
      (writeShellScriptBin "jq" ''exec ${lib.getExe jaq} "$@"'')
      (writeShellScriptBin "yq" ''exec ${lib.getExe jaq} --from yaml --to yaml "$@"'')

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
