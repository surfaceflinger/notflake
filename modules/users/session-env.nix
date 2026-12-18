{
  den.aspects.user.homeManager = { config, ... }: {
    # ly sources ~/.profile before niri-session imports it into systemd
    home.file.".profile".text = ''
      . "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh"
    '';
  };
}
