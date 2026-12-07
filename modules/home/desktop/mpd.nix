{ config, ... }: {
  services.mpd = {
    enable = true;
    musicDirectory = "${config.home.homeDirectory}/Music";
    extraConfig = ''
      auto_update "yes"
      filesystem_charset "UTF-8"
      replaygain "auto"
      restore_paused "yes"

      bind_to_address "$XDG_RUNTIME_DIR/mpd.sock"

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
}
