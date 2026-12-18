{
  den.aspects.niri.homeManager =
    { config, ... }:
    let
      dir = "${config.home.homeDirectory}/Pictures/Wallpapers";
    in
    {
      services.wpaperd = {
        enable = true;
        settings.default.path = dir;
      };

      systemd.user.tmpfiles.rules = [ "d ${dir} 0755 - - -" ];
    };
}
