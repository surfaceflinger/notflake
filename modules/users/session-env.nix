{
  den.aspects.user.homeManager = { config, lib, ... }: {
    # environment.d rejects empty assignments such as phantomstyle's QT_STYLE_OVERRIDE=
    options.systemd.user.sessionVariables = lib.mkOption {
      apply = lib.filterAttrs (_: value: value != "");
    };

    # ly sources ~/.profile before niri-session imports it into systemd
    config.home.file.".profile".source =
      "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";
  };
}
