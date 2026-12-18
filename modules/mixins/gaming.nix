{
  den.aspects.gaming.nixos = { pkgs, ... }: {
    boot = {
      kernelModules = [ "ntsync" ];
      # avoid split-lock throttling in proton games (https://www.phoronix.com/news/linux-splitlock-hurts-gaming)
      kernel.sysctl."kernel.split_lock_mitigate" = 0;
    };

    environment.sessionVariables = {
      PROTON_ENABLE_HDR = 1;
      PROTON_ENABLE_WAYLAND = 1;
      PROTON_USE_NTSYNC = 1;
    };

    environment.systemPackages = with pkgs; [
      furmark
      jazz2
      lunar-client
      mcpelauncher-ui-qt
      pcsx2
      rpcs3
      steamguard-cli
    ];

    # for roblox
    services.flatpak.enable = true;

    programs.gamescope = {
      enable = true;
      capSysNice = true;
    };

    programs.steam = {
      enable = true;
      dedicatedServer.openFirewall = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
      extraPackages = with pkgs; [
        nspr
        nss
        steamtinkerlaunch
        winetricks
      ];
      gamescopeSession.enable = true;
      localNetworkGameTransfers.openFirewall = true;
      protontricks.enable = true;
      remotePlay.openFirewall = true;
    };

    services.udev.packages = [ pkgs.game-devices-udev-rules ];
  };
}
