{ inputs, pkgs, ... }: {
  imports = [
    "${inputs.srvos.result}/nixos/desktop"
    ./bluetooth.nix
    ./mdns.nix
    ./networkmanager.nix
    ./printing.nix
    ./qt.nix
    ./system-packages.nix
    ./unharden.nix
  ];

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
    fontconfig.localConf = ''
      <?xml version='1.0'?>
      <!DOCTYPE fontconfig SYSTEM 'urn:fontconfig:fonts.dtd'>
      <fontconfig>
        <match target="font">
          <test qual="any" name="family" compare="eq">
            <string>IBM Plex Sans</string>
          </test>
          <edit name="fontfeatures" mode="assign">
            <string>+ss03</string>
            <string>-liga</string>
          </edit>
        </match>
      </fontconfig>
    '';
    packages = with pkgs; [
      constructium
      corefonts
      fairfax-hd
      ibm-plex
      vista-fonts
    ];
  };

  services = {
    libinput.enable = true;
    upower.enable = true;
    gnome.at-spi2-core.enable = true;
    gvfs.enable = true;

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
}
