{ config, ... }:
let
  fonts = config.stylix.fonts;
  iconTheme =
    if config.stylix.polarity == "dark" then config.stylix.icons.dark else config.stylix.icons.light;
in
{
  xdg.configFile."xdg-desktop-portal-luminous/config.toml".text = ''
    color_scheme = "${config.stylix.polarity}"
    accent_color = "${config.lib.stylix.colors.withHashtag.base0D}"
    contrast = "default"
    reduced_motion = "default"
    screenshot_permission_check = true
    remote_permission_check = true
    background_permission_default = "ask"
    usb_permission_check = true

    [interface]
    font_name = "${fonts.sansSerif.name} ${toString fonts.sizes.applications}"
    document_font_name = "${fonts.serif.name} 11"
    monospace_font_name = "${fonts.monospace.name} ${toString fonts.sizes.terminal}"
    icon_theme = "${iconTheme}"
    cursor_theme = "${config.stylix.cursor.name}"
    cursor_size = ${toString config.stylix.cursor.size}
    gtk_enable_primary_paste = false
  '';
}
