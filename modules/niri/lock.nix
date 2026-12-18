{
  den.aspects.niri = {
    # not programs.hyprlock: that module also forces services.hypridle on
    nixos = {
      security.pam.services.hyprlock = { };
    };

    homeManager = {
      programs.hyprlock = {
        enable = true;

        settings = {
          general.hide_cursor = true;

          input-field = {
            size = "200, 50";
            fade_on_empty = false;
            outline_thickness = 2;
          };
        };
      };
    };
  };
}
