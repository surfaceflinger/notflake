{
  den.aspects.blahaj.nixos = {
    # atk hub (webhid) configures the compx mice through hidraw
    services.udev.extraRules = ''
      # extraRules loads after 73-seat-late, so run the builtin ourselves
      SUBSYSTEM=="hidraw", ATTRS{idVendor}=="373b", ATTRS{idProduct}=="1278|128e", TAG+="uaccess", RUN{builtin}+="uaccess"
      # compx dfu bootloader
      SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3554", ATTRS{idProduct}=="f40e|f410", TAG+="uaccess", RUN{builtin}+="uaccess"
    '';
  };
}
