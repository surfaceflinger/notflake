{
  den.aspects.nat.provides.desktop.homeManager = { config, ... }: {
    services.mpdris2-rs = {
      enable = true;
      host = config.services.mpd.network.listenAddress;
    };

    services.mpd = {
      enable = true;
      musicDirectory = "${config.home.homeDirectory}/Music";
      network.listenAddress = "/run/user/${toString config.home.uid}/mpd.sock";
      extraConfig = ''
        auto_update "yes"
        filesystem_charset "UTF-8"
        replaygain "auto"
        restore_paused "yes"

        audio_output {
          type "pipewire"
          name "PipeWire"
        }

        audio_output {
          type "fifo"
          name "Visualizer"
          path "/tmp/mpd.fifo"
          format "44100:16:2"
        }
      '';
    };
  };
}
