{
  den.aspects.sjorapport.nixos = {
    # active: pixart touchpad can stay in legacy mouse mode when the probe-time
    # input mode write is lost; rebinding makes hid-multitouch set it again
    # https://community.frame.work/t/framework-12-omarchy-quattro-dead-touchpad-after-hibernation-reboot/84334
    systemd.services.rebind-pixart-touchpad = {
      description = "Rebind the PixArt touchpad to re-apply PTP mode";
      wantedBy = [ "multi-user.target" ];
      before = [ "display-manager.service" ];
      serviceConfig.Type = "oneshot";
      script = ''
        for dev in /sys/bus/hid/drivers/hid-multitouch/0018:093A:0239.*; do
          [ -e "$dev" ] || continue
          name=''${dev##*/}
          echo "$name" > /sys/bus/hid/drivers/hid-multitouch/unbind
          echo "$name" > /sys/bus/hid/drivers/hid-multitouch/bind
        done
      '';
    };

    powerManagement.resumeCommands = "systemctl restart rebind-pixart-touchpad.service";

    # alternatives: comment out the active service and/or resumeCommands above first

    # alternative: load hid-multitouch before udev probes the touchpad so
    # hid-generic never binds it first; needs a few cold-boot tests
    # boot.initrd.kernelModules = [ "hid_multitouch" ];

    # alternative: same but loaded in stage 2 before udev coldplug (racier)
    # boot.kernelModules = [ "hid_multitouch" ];

    # alternative: rebind the i2c-hid device instead of the hid driver
    # systemd.services.rebind-pixart-touchpad = {
    #   description = "Rebind the PixArt touchpad to re-apply PTP mode";
    #   wantedBy = [ "multi-user.target" ];
    #   before = [ "display-manager.service" ];
    #   serviceConfig.Type = "oneshot";
    #   script = ''
    #     dev=/sys/bus/i2c/devices/i2c-PIXA3854:00
    #     [ -e "$dev" ] || exit 0
    #     echo i2c-PIXA3854:00 > /sys/bus/i2c/drivers/i2c_hid_acpi/unbind
    #     echo i2c-PIXA3854:00 > /sys/bus/i2c/drivers/i2c_hid_acpi/bind
    #   '';
    # };
  };
}
