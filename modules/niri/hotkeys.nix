{
  den.aspects.niri.homeManager =
    {
      config,
      lib,
      osConfig,
      ...
    }:
    let
      ashellMsg = cmd: {
        allow-when-locked = true;
        action.spawn = [
          "ashell"
          "msg"
          cmd
        ];
      };

      workspaceBinds =
        lib.genList (i: i + 1) 9
        |> lib.concatMap (n: [
          {
            name = "Mod+${toString n}";
            value.action.focus-workspace = n;
          }
          {
            name = "Mod+Ctrl+${toString n}";
            value.action.move-column-to-workspace = n;
          }
        ])
        |> builtins.listToAttrs;
    in
    {
      programs.niri.settings.binds = {
        "Mod+R".action.spawn = "ghostty";
        "Mod+T".action.spawn = "ghostty";
        # the systemd server is not a window, so check niri's window list
        "Mod+D".action.spawn-sh = "niri msg windows | grep -qF 'com.chmouel.raffi' || raffi";
        "Super+Alt+L".action.spawn-sh = config.services.hypridle.settings.general.lock_cmd;
        "Mod+Shift+N".action.spawn-sh =
          "if systemctl --user is-active --quiet sunsetr; then systemctl --user stop sunsetr; else systemctl --user start sunsetr; fi";
        "Ctrl+M" = ashellMsg "microphone-toggle-mute";
        "AudioRaiseVolume" = ashellMsg "volume-up";
        "AudioLowerVolume" = ashellMsg "volume-down";
        "AudioMute" = ashellMsg "volume-toggle-mute";
        "AudioMicMute" = ashellMsg "microphone-toggle-mute";
        "MonBrightnessUp" = ashellMsg "brightness-up";
        "MonBrightnessDown" = ashellMsg "brightness-down";
        "Mod+Shift+Slash".action.show-hotkey-overlay = [ ];
        "Super+Alt+S".allow-when-locked = true;
        "Super+Alt+S".hotkey-overlay.hidden = true;
        "Super+Alt+S".action.spawn-sh = "pkill orca || exec orca";
        "TouchpadToggle".repeat = false;
        "TouchpadToggle".action.toggle-touchpad = [ ];
        "Mod".repeat = false;
        "Mod".release.toggle-overview = [ ];
        "Mod+Q".repeat = false;
        "Mod+Q".action.close-window = [ ];
        "Alt+F4".repeat = false;
        "Alt+F4".action.close-window = [ ];
        "Mod+Left".action.focus-column-left = [ ];
        "Mod+Down".action.focus-window-down = [ ];
        "Mod+Up".action.focus-window-up = [ ];
        "Mod+Right".action.focus-column-right = [ ];
        "Mod+H".action.focus-column-left = [ ];
        "Mod+J".action.focus-window-down = [ ];
        "Mod+K".action.focus-window-up = [ ];
        "Mod+L".action.focus-column-right = [ ];
        "Mod+Ctrl+Left".action.move-column-left = [ ];
        "Mod+Ctrl+Down".action.move-window-down = [ ];
        "Mod+Ctrl+Up".action.move-window-up = [ ];
        "Mod+Ctrl+Right".action.move-column-right = [ ];
        "Mod+Ctrl+H".action.move-column-left = [ ];
        "Mod+Ctrl+J".action.move-window-down = [ ];
        "Mod+Ctrl+K".action.move-window-up = [ ];
        "Mod+Ctrl+L".action.move-column-right = [ ];
        "Mod+Home".action.focus-column-first = [ ];
        "Mod+End".action.focus-column-last = [ ];
        "Mod+Ctrl+Home".action.move-column-to-first = [ ];
        "Mod+Ctrl+End".action.move-column-to-last = [ ];
        "Mod+Shift+Left".action.focus-monitor-left = [ ];
        "Mod+Shift+Down".action.focus-monitor-down = [ ];
        "Mod+Shift+Up".action.focus-monitor-up = [ ];
        "Mod+Shift+Right".action.focus-monitor-right = [ ];
        "Mod+Shift+H".action.focus-monitor-left = [ ];
        "Mod+Shift+J".action.focus-monitor-down = [ ];
        "Mod+Shift+K".action.focus-monitor-up = [ ];
        "Mod+Shift+L".action.focus-monitor-right = [ ];
        "Mod+Shift+Ctrl+Left".action.move-column-to-monitor-left = [ ];
        "Mod+Shift+Ctrl+Down".action.move-column-to-monitor-down = [ ];
        "Mod+Shift+Ctrl+Up".action.move-column-to-monitor-up = [ ];
        "Mod+Shift+Ctrl+Right".action.move-column-to-monitor-right = [ ];
        "Mod+Shift+Ctrl+H".action.move-column-to-monitor-left = [ ];
        "Mod+Shift+Ctrl+J".action.move-column-to-monitor-down = [ ];
        "Mod+Shift+Ctrl+K".action.move-column-to-monitor-up = [ ];
        "Mod+Shift+Ctrl+L".action.move-column-to-monitor-right = [ ];
        "Mod+Page_Down".action.focus-workspace-down = [ ];
        "Mod+Page_Up".action.focus-workspace-up = [ ];
        "Mod+U".action.focus-workspace-down = [ ];
        "Mod+I".action.focus-workspace-up = [ ];
        "Mod+Ctrl+Page_Down".action.move-column-to-workspace-down = [ ];
        "Mod+Ctrl+Page_Up".action.move-column-to-workspace-up = [ ];
        "Mod+Ctrl+U".action.move-column-to-workspace-down = [ ];
        "Mod+Ctrl+I".action.move-column-to-workspace-up = [ ];
        "Mod+Ctrl+Shift+Page_Down".action.move-column-to-new-workspace-below = [ ];
        "Mod+Ctrl+Shift+Page_Up".action.move-column-to-new-workspace-above = [ ];
        "Mod+Ctrl+Shift+U".action.move-column-to-new-workspace-below = [ ];
        "Mod+Ctrl+Shift+I".action.move-column-to-new-workspace-above = [ ];
        "Mod+Shift+Page_Down".action.move-workspace-down = [ ];
        "Mod+Shift+Page_Up".action.move-workspace-up = [ ];
        "Mod+Shift+U".action.move-workspace-down = [ ];
        "Mod+Shift+I".action.move-workspace-up = [ ];
        "Super+Shift+Alt+Left".action.move-workspace-to-monitor-left = [ ];
        "Super+Shift+Alt+Down".action.move-workspace-to-monitor-down = [ ];
        "Super+Shift+Alt+Up".action.move-workspace-to-monitor-up = [ ];
        "Super+Shift+Alt+Right".action.move-workspace-to-monitor-right = [ ];
        "Super+Shift+Alt+H".action.move-workspace-to-monitor-left = [ ];
        "Super+Shift+Alt+J".action.move-workspace-to-monitor-down = [ ];
        "Super+Shift+Alt+K".action.move-workspace-to-monitor-up = [ ];
        "Super+Shift+Alt+L".action.move-workspace-to-monitor-right = [ ];
        "Mod+WheelScrollDown".cooldown-ms = 150;
        "Mod+WheelScrollDown".action.focus-workspace-down = [ ];
        "Mod+WheelScrollUp".cooldown-ms = 150;
        "Mod+WheelScrollUp".action.focus-workspace-up = [ ];
        "Mod+Ctrl+WheelScrollDown".cooldown-ms = 150;
        "Mod+Ctrl+WheelScrollDown".action.move-column-to-workspace-down = [ ];
        "Mod+Ctrl+WheelScrollUp".cooldown-ms = 150;
        "Mod+Ctrl+WheelScrollUp".action.move-column-to-workspace-up = [ ];
        "Mod+WheelScrollRight".action.focus-column-right = [ ];
        "Mod+WheelScrollLeft".action.focus-column-left = [ ];
        "Mod+Ctrl+WheelScrollRight".action.move-column-right = [ ];
        "Mod+Ctrl+WheelScrollLeft".action.move-column-left = [ ];
        "Mod+Shift+WheelScrollDown".action.focus-column-right = [ ];
        "Mod+Shift+WheelScrollUp".action.focus-column-left = [ ];
        "Mod+Ctrl+Shift+WheelScrollDown".action.move-column-right = [ ];
        "Mod+Ctrl+Shift+WheelScrollUp".action.move-column-left = [ ];
        "Mod+BracketLeft".action.consume-or-expel-window-left = [ ];
        "Mod+BracketRight".action.consume-or-expel-window-right = [ ];
        "Mod+Comma".action.consume-window-into-column = [ ];
        "Mod+Period".action.expel-window-from-column = [ ];
        "Mod+Shift+R".action.switch-preset-column-width-back = [ ];
        "Mod+Ctrl+Shift+R".action.switch-preset-window-height = [ ];
        "Mod+Ctrl+R".action.reset-window-height = [ ];
        "Mod+F".action.maximize-column = [ ];
        "Mod+Shift+F".action.fullscreen-window = [ ];
        "Mod+M".action.maximize-window-to-edges = [ ];
        "Mod+Ctrl+F".action.expand-column-to-available-width = [ ];
        "Mod+C".action.center-column = [ ];
        "Mod+Ctrl+C".action.center-visible-columns = [ ];
        "Mod+Minus".action.set-column-width = "-10%";
        "Mod+Equal".action.set-column-width = "+10%";
        "Mod+Shift+Minus".action.set-window-height = "-10%";
        "Mod+Shift+Equal".action.set-window-height = "+10%";
        "Mod+V".action.toggle-window-floating = [ ];
        "Mod+Shift+V".action.switch-focus-between-floating-and-tiling = [ ];
        "Mod+W".action.toggle-column-tabbed-display = [ ];
        "Print".action.screenshot = [ ];
        "Ctrl+Print".action.screenshot-screen = [ ];
        "Alt+Print".action.screenshot-window = [ ];
        "Super+Alt+M".action.set-dynamic-cast-monitor = [ ];
        "Super+Alt+W".action.set-dynamic-cast-window = [ ];
        "Super+Alt+C".action.clear-dynamic-cast-target = [ ];
        "Mod+Escape".allow-inhibiting = false;
        "Mod+Escape".action.toggle-keyboard-shortcuts-inhibit = [ ];
        "Mod+Shift+E".action.quit = [ ];
        "Ctrl+Alt+Delete".action.quit = [ ];
        "Mod+Shift+P".action.power-off-monitors = [ ];
      }
      // workspaceBinds
      // lib.optionalAttrs osConfig.services.iio-niri.enable {
        "Mod+Shift+B".action.spawn = [
          "iio-niri"
          "msg"
          "toggle-lock-rotation"
        ];
      };
    };
}
