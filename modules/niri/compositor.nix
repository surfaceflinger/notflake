{ inputs, ... }: {
  den.aspects.niri = {
    nixos =
      { pkgs, ... }:
      let
        niriPkg = inputs.niri.packages.${pkgs.stdenv.hostPlatform.system}.niri;
      in
      {
        environment.systemPackages = [ niriPkg ];

        services.displayManager = {
          sessionPackages = [ niriPkg ];
          defaultSession = "niri";
        };
      };

    homeManager = { pkgs, ... }: {
      imports = [
        inputs.niri-flake.homeModules.config
        inputs.niri-flake.homeModules.stylix
      ];

      programs.niri = {
        package = inputs.niri.packages.${pkgs.stdenv.hostPlatform.system}.niri;

        settings = {
          includes = [
            {
              # niri-flake lacks allow-tearing and fullscreen-only vrr; stringify so kdl doesn't emit a typed path
              path = "${pkgs.writeText "niri-window-rules.kdl" ''
                window-rule {
                    match app-id=r#"^steam_app_"#
                    match app-id=r#"^java$"#
                    allow-tearing true
                }
                window-rule {
                    variable-refresh-rate "fullscreen-only"
                }
              ''}";
            }
          ];

          prefer-no-csd = true;

          layout = {
            gaps = 0;

            # focus-ring draws outside the window and clips at gaps 0; an inner 2px border stays visible
            border = {
              enable = true;
              width = 2;
            };
            focus-ring.enable = false;
          };

          input = {
            keyboard.xkb.layout = "pl";
            touchpad = {
              tap = true;
              natural-scroll = false;
            };
            mouse.accel-profile = "flat";

            # the power key goes to logind, see desktop-env
            power-key-handling.enable = false;
          };

          hotkey-overlay.skip-at-startup = true;
          screenshot.path = "~/Pictures/Screenshots/Screenshot from %Y-%m-%d %H-%M-%S.png";
          gestures.hot-corners = {
            top-left = true;
            top-right = false;
            bottom-left = false;
            bottom-right = false;
          };

          window-rules = [
            {
              # avoid painting a solid border-colored rect behind CSD windows
              draw-border-with-background = false;
            }
            {
              matches = [ { app-id = "^(bitwarden|org\\.telegram\\.desktop|vesktop)$"; } ];
              open-on-workspace = "1";
            }
            {
              matches = [ { app-id = "^org\\.telegram\\.desktop$"; } ];
              default-column-width.proportion = 0.33333;
            }
            {
              matches = [ { app-id = "^vesktop$"; } ];
              default-column-width.proportion = 0.66667;
            }
            {
              matches = [ { app-id = "^(?i:(org\\.squidowl\\.)?halloy)$"; } ];
              open-on-workspace = "1";
              default-column-width.proportion = 1.0;
            }
            {
              matches = [ { app-id = "^(Schizofox|firefox)$"; } ];
              open-on-workspace = "2";
            }
            {
              matches = [ { app-id = "^(lunarclient|org\\.prismlauncher\\.PrismLauncher|slack)$"; } ];
              open-on-workspace = "3";
            }
            {
              matches = [ { app-id = "^steam$"; } ];
              open-on-workspace = "4";
            }
            {
              matches = [
                {
                  app-id = "^steam$";
                  title = "^notificationtoasts_[0-9]+_desktop$";
                }
              ];
              open-floating = true;
              open-focused = false;
              default-floating-position = {
                x = 10;
                y = 10;
                relative-to = "bottom-right";
              };
            }
            {
              matches = [
                {
                  app-id = "^org\\.telegram\\.desktop$";
                  title = "^Media viewer$";
                }
                { app-id = "^(xdg-desktop-portal-kde|org\\.freedesktop\\.impl\\.portal\\.desktop\\.kde)$"; }
                { title = "^(Open File|Save File|Save As|Open Folder|File Upload|Authentication Required)$"; }
                {
                  app-id = "^(Schizofox|firefox)$";
                  title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture)(.*)$";
                }
              ];
              open-floating = true;
            }
          ];

          workspaces = {
            "1" = { };
            "2" = { };
            "3" = { };
            "4" = { };
          };

          spawn-at-startup = [ { argv = [ "ashell" ]; } ];
        };
      };

      home.packages = [
        inputs.niri-flake.packages.${pkgs.stdenv.hostPlatform.system}.xwayland-satellite-unstable
      ];
    };
  };
}
