{ self, ... }: {
  den.aspects.niri.homeManager =
    { lib, pkgs, ... }:
    let
      # use the same logind session as hypridle's sleep inhibitor
      locked = ''[ "$(${lib.getExe' pkgs.systemd "loginctl"} show-session auto -P LockedHint)" = yes ]'';
      systemctl = lib.getExe' pkgs.systemd "systemctl";

      lockCmd = "${pkgs.writeShellScript "idle-lock" ''
        # niri keeps LockedHint set when a locker crashes and accepts a replacement
        if ${locked} && ${lib.getExe' pkgs.procps "pgrep"} --quiet -xu "$EUID" hyprlock; then
          exit 0
        fi
        niri msg action power-off-monitors
        exec ${lib.getExe pkgs.hyprlock}
      ''}";

      suspendWhen =
        name: glob: supplyType: value:
        "${pkgs.writeShellScript name ''
          for file in ${glob}; do
            [ -r "$file" ] || continue
            [ "$(cat "''${file%/*}/type" 2>/dev/null)" = "${supplyType}" ] || continue
            if [ "$(cat "$file")" = "${value}" ]; then
              exec ${systemctl} suspend
            fi
          done
        ''}";
    in
    {
      services.hypridle = {
        enable = true;
        package = self.packages.${pkgs.stdenv.hostPlatform.system}.hypridle-niri;

        settings = {
          general = {
            # niri forwards org.freedesktop.ScreenSaver inhibitors through wayland
            ignore_dbus_inhibit = true;
            inhibit_sleep = 3;
            lock_cmd = lockCmd;
            before_sleep_cmd = lockCmd;
          };

          listener = [
            {
              timeout = 30;
              on-timeout = "${locked} && niri msg action power-off-monitors";
            }
            {
              timeout = 180;
              on-timeout = lockCmd;
            }
            {
              timeout = 300;
              on-timeout =
                suspendWhen "idle-suspend-battery" "/sys/class/power_supply/BAT*/status" "Battery"
                  "Discharging";
            }
            {
              timeout = 1200;
              on-timeout = suspendWhen "idle-suspend" "/sys/class/power_supply/*/online" "Mains" "1";
            }
          ];
        };
      };
    };
}
