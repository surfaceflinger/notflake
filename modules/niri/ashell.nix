{ inputs, ... }: {
  den.aspects.niri.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      programs.ashell = {
        enable = true;
        package = inputs.qshell.packages.${pkgs.stdenv.hostPlatform.system}.default;

        settings = {
          layer = "Top";
          enable_esc_key = true;

          modules = {
            left = [ "Workspaces" ];
            center = [ "Tempo" ];
            right = [
              [
                "MediaPlayer"
                "Privacy"
                "Notifications"
                "Tray"
                "Settings"
              ]
            ];
          };

          workspaces = {
            visibility_mode = "MonitorSpecific";
            indicator_format = "NameAndIcons";
          };

          notifications = {
            toast_position = "TopCenter";
            grouped = true;
          };

          settings = {
            indicators = [
              "IdleInhibitor"
              "PowerProfile"
              "Audio"
              "Microphone"
              "Bluetooth"
              "Network"
              "Vpn"
              "Battery"
              "Brightness"
              "PeripheralBattery"
            ];
            lock_cmd = lib.getExe pkgs.hyprlock;
            # an explicit click should not be blocked by idle inhibitors
            suspend_cmd = "${lib.getExe' pkgs.systemd "systemctl"} suspend --ignore-inhibitors";
            # quit niri so ly comes back instead of leaving a dead session behind
            logout_cmd = "niri msg action quit";
            # wiremix and the ashell OSD should allow the same overdrive
            max_volume = 150;
          };

          media_player.menu_visualizer = true;
          # a title in the bar widens the right group and pushes the clock off-center
          media_player.indicator_format = "Icon";

          tempo.weather_location = {
            City = "Warsaw";
          };
          tempo.weather_indicator = "None";

          osd = {
            enabled = true;
            show_volume_percentage = true;
            show_brightness_percentage = true;
          };

          animations.enabled = true;

          appearance = {
            font_name = config.stylix.fonts.sansSerif.name;

            # one token above each module's default
            modules = {
              workspaces.font_size = "sm";
              tempo.font_size = "lg";
              media_player.font_size = "lg";
              privacy.font_size = "lg";
              notifications.font_size = "lg";
              settings.font_size = "lg";
            };
            warning_color = config.lib.stylix.colors.withHashtag.base09;

            bar = {
              surface = "solid";
            };
          };
        };
      };

      # the media menu visualizer shells out to cava
      home.packages = [ pkgs.cava ];
    };
}
