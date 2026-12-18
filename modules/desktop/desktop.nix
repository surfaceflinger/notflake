{ den, inputs, ... }: {
  den.aspects.desktop = {
    includes = [
      den.aspects.mdns
      den.aspects.networkmanager
    ];

    nixos = { pkgs, ... }: {
      imports = [ "${inputs.srvos}/nixos/desktop" ];

      time.timeZone = "Europe/Warsaw";
      location.provider = "geoclue2";

      services.openssh.enable = true;

      environment.sessionVariables = {
        FREETYPE_PROPERTIES = "autofitter:no-stem-darkening=0 autofitter:darkening-parameters=500,0,1000,500,2500,500,4000,0 cff:no-stem-darkening=0 type1:no-stem-darkening=0 t1cid:no-stem-darkening=0";
        QT_NO_SYNTHESIZED_BOLD = 1;
        NIXOS_OZONE_WL = "1";
      };

      # agy still uploads telemetry to play.googleapis.com with telemetry off
      networking.hosts = {
        "0.0.0.0" = [ "play.googleapis.com" ];
        "::" = [ "play.googleapis.com" ];
      };

      fonts = {
        fontconfig.cache32Bit = true;
        packages = with pkgs; [
          atkinson-hyperlegible-next
          cascadia-code
          corefonts
          lora
          vista-fonts
        ];
      };

      hardware.ledger.enable = true;

      services = {
        libinput.enable = true;
        upower.enable = true;
        gnome.at-spi2-core.enable = true;
        gvfs.enable = true;
        trezord.enable = true;

        gnome.gnome-keyring.enable = false;
        gnome.gcr-ssh-agent.enable = false;
        oo7.enable = true;

        # graphical-desktop pulls speechd and ~700 MiB of mbrola voices
        speechd.enable = false;
        # power management is tlp/tuned's job
        power-profiles-daemon.enable = false;

        logind.settings.Login.HandlePowerKey = "ignore";
      };

      xdg.portal.enable = true;

      programs.dconf.enable = true;

      programs.ssh.startAgent = true;
    };

    homeManager.services.podman.enable = true;
  };
}
