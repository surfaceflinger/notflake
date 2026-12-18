{
  den.aspects.niri.homeManager =
    { lib, pkgs, ... }:
    let
      pidof = lib.getExe' pkgs.procps "pidof";
      systemctl = lib.getExe' pkgs.systemd "systemctl";

      lockAndBlank = pkgs.writeShellScript "idle-lock" ''
        niri msg action power-off-monitors
        exec ${lib.getExe pkgs.hyprlock}
      '';

      lockCmd = "${pidof} hyprlock || ${lockAndBlank}";

      suspendWhen =
        name: glob: value:
        "${pkgs.writeShellScript name ''
          for file in ${glob}; do
            [ -r "$file" ] || continue
            if [ "$(cat "$file")" = "${value}" ]; then
              exec ${systemctl} suspend
            fi
          done
        ''}";
    in
    {
      services.hypridle = {
        enable = true;

        settings = {
          general = {
            lock_cmd = lockCmd;
            before_sleep_cmd = lockCmd;
          };

          listener = [
            {
              timeout = 30;
              on-timeout = "${pidof} hyprlock && niri msg action power-off-monitors";
            }
            {
              timeout = 180;
              on-timeout = "${lockAndBlank}";
            }
            {
              timeout = 300;
              on-timeout = suspendWhen "idle-suspend-battery" "/sys/class/power_supply/BAT*/status" "Discharging";
            }
            {
              timeout = 1200;
              on-timeout = suspendWhen "idle-suspend" "/sys/class/power_supply/*/online" "1";
            }
          ];
        };
      };
    };
}
