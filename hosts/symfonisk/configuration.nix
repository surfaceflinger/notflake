{ inputs, lib, ... }: {
  imports = [
    "${inputs.nixos-hardware}/common/pc"
    "${inputs.nixos-hardware}/common/pc/ssd"
    ../../modules/nixos/desktop-env/networkmanager.nix
    ./mopidy.nix
    ../../modules/nixos/mixin-www
    ../../modules/nixos/server
    ../../modules/nixos/tower
    ./storage.nix
  ];

  nixpkgs.hostPlatform = "x86_64-linux";

  hardware.enableRedistributableFirmware = true;
  boot = {
    loader.limine = {
      biosDevice = "/dev/sda";
      biosSupport = true;
    };
    initrd.availableKernelModules = [
      "ehci_pci"
      "pata_via"
      "sd_mod"
      "uhci_hcd"
      "usbhid"
      "usb_storage"
    ];
    kernelModules = [ "kvm-intel" ];
  };
  # via eden x2 lacks hardware support for most cpu mitigations
  nix-mineral.settings.kernel.cpu-mitigations = lib.mkForce "unspecified";

  services.logind.settings.Login = {
    HandlePowerKeyLongPress = "poweroff";
    HandlePowerKey = "suspend";
  };
  systemd.sleep.settings.Sleep.AllowSuspend = lib.mkForce "yes";
}
