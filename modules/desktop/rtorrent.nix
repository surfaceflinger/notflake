{ inputs, ... }: {
  den.aspects.desktop.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      stateDirectory = "${config.xdg.stateHome}/rtorrent";
      defaultDownloadDirectory = "${config.home.homeDirectory}/Torrents";

      configFile = pkgs.writeText "rtorrent.rc" ''
        network.listen.port.range.set = 51413-51413
        network.listen.port.random.set = no

        dht.mode.set = on
        dht.add_node = router.bittorrent.com:6881
        dht.add_node = router.utorrent.com:6881
        dht.add_node = dht.transmissionbt.com:6881
        dht.add_node = dht.libtorrent.org:25401

        session.path.set = ${stateDirectory}
        directory.default.set = ${defaultDownloadDirectory}
        system.file.allocate.set = 1

        schedule = monitor_diskspace, 15, 60, ((close_low_diskspace, 1000M))

        log.open_file = "log", ${stateDirectory}/rtorrent.log
        log.add_output = "errors", "log"
      '';
    in
    {
      home.packages = [
        inputs.rtremotesf.packages.${pkgs.stdenv.hostPlatform.system}.default
        pkgs.rtorrent
      ];

      systemd.user.tmpfiles.rules = [ "d ${defaultDownloadDirectory} 0755 - - -" ];

      systemd.user.services.rtorrent = {
        Unit.Description = "rtorrent BitTorrent client";

        # intentionally without Install.WantedBy so it is started manually
        Service = {
          Type = "simple";
          # rtorrent polls stdin with epoll, which rejects /dev/null; feed it a pipe instead
          ExecStart = "${lib.getExe pkgs.bash} -c 'exec ${lib.getExe pkgs.rtorrent} -n -o import=${configFile} -o network.scgi.open_local=%t/rtorrent/rtorrent.sock < <(exec ${lib.getExe' pkgs.coreutils "sleep"} infinity)'";
          WorkingDirectory = stateDirectory;

          # sockets are allocated per category from this ulimit
          LimitNOFILE = 16384;

          StateDirectory = "rtorrent";
          StateDirectoryMode = "0700";
          RuntimeDirectory = "rtorrent";
          RuntimeDirectoryMode = "0700";

          Restart = "on-failure";
          RestartSec = 5;

          StandardOutput = "null";
          StandardError = "journal";
          SyslogIdentifier = "rtorrent";

          NoNewPrivileges = true;
          ProtectSystem = "strict";
          ProtectHome = "read-only";
          ProtectKernelTunables = true;
          ProtectKernelModules = true;
          ProtectKernelLogs = true;
          ProtectControlGroups = true;
          ProtectClock = true;
          ProtectHostname = true;
          ProtectProc = "invisible";
          PrivateTmp = true;
          PrivateDevices = true;
          DevicePolicy = "closed";
          RemoveIPC = true;

          CapabilityBoundingSet = "";
          RestrictNamespaces = true;
          RestrictRealtime = true;
          RestrictSUIDSGID = true;
          LockPersonality = true;
          MemoryDenyWriteExecute = true;
          SystemCallArchitectures = "native";
          SystemCallFilter = [
            "@system-service"
            "~@privileged"
            "~@mount"
            "~@debug"
            "~@cpu-emulation"
            "~@obsolete"
            "~@raw-io"
            "~@reboot"
            "~@swap"
            "~@module"
          ];
          RestrictAddressFamilies = [
            "AF_INET"
            "AF_INET6"
            "AF_NETLINK"
            "AF_UNIX"
          ];

          ReadWritePaths = [
            stateDirectory
            defaultDownloadDirectory
            "${config.home.homeDirectory}/Downloads"
          ];
        };
      };
    };
}
