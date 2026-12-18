{
  den.aspects.desktop.homeManager = {
    dconf.settings = {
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
  };
}
