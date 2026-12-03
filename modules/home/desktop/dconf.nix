{ config, ... }:
let
  fonts = config.stylix.fonts;
in
{
  dconf.settings = {
    # gtk apps read these even outside a gnome session
    "org/gnome/desktop/interface" = {
      accent-color = "pink";
      color-scheme = if config.stylix.polarity == "dark" then "prefer-dark" else "default";
      document-font-name = "${fonts.serif.name} 11";
      font-name = "${fonts.sansSerif.name} ${toString fonts.sizes.applications}";
      gtk-enable-primary-paste = false;
      monospace-font-name = "${fonts.monospace.name} ${toString fonts.sizes.terminal}";
    };

    # virt-manager
    "org/virt-manager/virt-manager" = {
      xmleditor-enabled = true;
    };

    "org/virt-manager/virt-manager/console" = {
      auto-redirect = false;
    };

    "org/virt-manager/virt-manager/new-vm" = {
      cpu-default = "host-passthrough";
      firmware = "uefi";
      graphics-type = "system";
    };
  };
}
