{
  den.aspects.nat.provides.desktop.homeManager =
    {
      config,
      lib,
      osConfig,
      ...
    }:
    {
      xdg.autostart.entries = [
        "${config.programs.halloy.package}/share/applications/org.squidowl.halloy.desktop"
      ];

      programs.halloy = {
        enable = true;

        settings = {
          servers =
            {
              RizonAlt = "RizonAlt";
              LiberaChat = "irc.libera.chat";
              Rizon = "irc.rizon.net";
              OFTC = "irc.oftc.net";
            }
            |> lib.mapAttrs (
              _: network: {
                chathistory = true;
                nickname = "nat";
                password_file = "soju-jattelik.passwd";
                port = 6667;
                server = "jattelik";
                username = "nat/${network}@halloy-${osConfig.networking.hostName}";
                use_tls = false;
              }
            );

          # halloy sizes are px, stylix sizes are pt at 96 dpi
          font.size = lib.mkForce (builtins.div (config.stylix.fonts.sizes.terminal * 4 + 1) 3);

          actions.sidebar = {
            buffer = "replace-pane";
            focused_buffer = "close-pane";
          };

          buffer = {
            server_messages = {
              join.smart = 180;
              part.smart = 180;
              quit.smart = 180;
              topic.enabled = false;
            };

            nickname.brackets = {
              left = "";
              right = ":";
            };

            timestamp = {
              format = "%T";
              brackets = {
                left = "[";
                right = "]";
              };
            };

            channel = {
              nicklist.alignment = "left";
              topic.enabled = true;
            };
          };

          highlights = {
            # avoid notifications when people talk about NAT
            nickname.exclude = [ "*" ];
            match = [
              {
                words = [
                  "@nat"
                  "nat:"
                  "nat1337"
                ];
                case_insensitive = true;
              }
            ];
          };

          notifications = lib.genAttrs [ "direct_message" "highlight" "file_transfer_request" ] (_: {
            show_toast = true;
            delay = 5;
          });
        };
      };
    };
}
