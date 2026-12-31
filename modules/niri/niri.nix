{ inputs, ... }:
let
  niriPkg =
    pkgs:
    inputs.niri.packages.${pkgs.stdenv.hostPlatform.system}.niri.overrideAttrs {
      # rev is no longer on any branch in PolyMeilex/libdisplay-info-rs; fetchgit fetches unadvertised commits by sha
      cargoDeps = pkgs.rustPlatform.importCargoLock {
        lockFile = "${inputs.niri}/Cargo.lock";
        allowBuiltinFetchGit = true;
        outputHashes."libdisplay-info-0.3.0" = "sha256-aP/ZTATArRJDxAf8vXTVBh+UFQTVungUYXk5ifr70rI=";
      };
    };
in
{
  den.aspects.niri = {
    nixos =
      { pkgs, ... }:
      let
        niri = niriPkg pkgs;
      in
      {
        environment.systemPackages = [ niri ];

        services.displayManager = {
          sessionPackages = [ niri ];
          defaultSession = "niri";
        };
      };

    homeManager = { config, pkgs, ... }: {
      imports = [
        inputs.niri-flake.homeModules.config
        inputs.niri-flake.homeModules.stylix
      ];

      programs.niri = {
        package = niriPkg pkgs;

        settings = {
          includes = [
            {
              # niri-flake lacks allow-tearing, fullscreen-only vrr, and offscreen-fps; stringify so kdl doesn't emit a typed path
              path = "${pkgs.writeText "niri-window-rules.kdl" ''
                window-rule {
                    match app-id=r#"^steam_app_"#
                    match app-id=r#"^java$"#
                    allow-tearing true
                }
                window-rule {
                    match app-id=r#"^java$"#
                    match app-id=r#"^Minecraft"#
                    offscreen-fps 1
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
              width = 2;
              # stylix defaults the focused border to blue; use the theme's pink
              active.color = config.lib.stylix.colors.withHashtag.base0E;
              inactive.color = config.lib.stylix.colors.withHashtag.base03;
            };
          };

          input = {
            keyboard.xkb.layout = "pl";
            touchpad.natural-scroll = false;
            mouse.accel-profile = "flat";

            # the power key goes to logind, see modules/desktop/desktop.nix
            power-key-handling.enable = false;
          };

          hotkey-overlay.skip-at-startup = true;

          window-rules = [
            {
              # avoid painting a solid border-colored rect behind CSD windows
              draw-border-with-background = false;
              on-xdg-activate = "set-urgent";
            }
            {
              matches = [ { app-id = "^org\\.telegram\\.desktop$"; } ];
              open-on-workspace = "1";
              default-column-width.proportion = 0.33333;
            }
            {
              matches = [ { app-id = "^vesktop$"; } ];
              open-on-workspace = "1";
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
              matches = [ { app-id = "^(lunarclient|org\\.prismlauncher\\.PrismLauncher)$"; } ];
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
                { app-id = "^(xdg-desktop-portal-lxqt|org\\.freedesktop\\.impl\\.portal\\.desktop\\.lxqt)$"; }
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
