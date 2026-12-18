{ inputs, ... }: {
  den.aspects.laptop.nixos = { config, lib, ... }: {
    imports = [ "${inputs.nixos-hardware}/common/pc/laptop" ];

    services.logind.settings.Login = {
      HandleLidSwitchDocked = "ignore";
      HandleLidSwitchExternalPower = "lock";
      HandleLidSwitch = "suspend";
    };

    services.thermald.enable = lib.mkIf config.services.throttled.enable false;

    services.tlp = {
      enable = true;
      pd.enable = true;
      settings = {
        START_CHARGE_THRESH_BAT0 = 85;
        START_CHARGE_THRESH_BAT1 = 85;
        STOP_CHARGE_THRESH_BAT0 = 90;
        STOP_CHARGE_THRESH_BAT1 = 90;
        # keep kernel default since some platforms only support s0ix
        MEM_SLEEP_ON_AC = "";
        MEM_SLEEP_ON_BAT = "";
        MEM_SLEEP_ON_SAV = "";
        # tlp only resets no_turbo when every profile sets it explicitly
        CPU_BOOST_ON_AC = 1;
        CPU_BOOST_ON_BAT = 1;
        CPU_BOOST_ON_SAV = 0;
      };
    };
  };
}
