{ config, ... }: {
  xdg.configFile."xdg-desktop-portal-luminous/config.toml".text = ''
    color_scheme = "${config.stylix.polarity}"
    accent_color = "${config.lib.stylix.colors.withHashtag.base0D}"
    contrast = "default"
    reduced_motion = "default"
    screenshot_permission_check = true
    remote_permission_check = true
    background_permission_default = "ask"
    usb_permission_check = true
  '';
}
