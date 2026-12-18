{ self, ... }: {
  den.aspects.desktop.homeManager = { pkgs, ... }: {
    programs.mpv = {
      enable = true;
      scripts = with pkgs; [
        mpvScripts.mpris
        mpvScripts.mpv-webm
        mpvScripts.quality-menu
        self.packages.${pkgs.stdenv.hostPlatform.system}.mpv-shader-stacks
      ];
      bindings = {
        "CTRL+s" = "script-binding shader_stacks/select";
        "CTRL+0" = ''no-osd change-list glsl-shaders clr ""; show-text "GLSL shaders cleared"'';
        "Alt+f" = "script-binding quality_menu/audio_formats_toggle";
        "F" = "script-binding quality_menu/video_formats_toggle";
      };
      config = {
        dither-depth = 8;
        profile = "high-quality";
        scale-antiring = 0.6;
        vo = "gpu-next";

        keep-open = true;
        save-position-on-quit = true;

        screenshot-directory = "~~desktop/Pictures/mpv/";
        screenshot-format = "png";
        screenshot-template = "%F-%p-%n";

        alang = "jpn,ja";
        slang = "enm,eng,en";

        hwdec = "auto-safe";
        ytdl-format = "bestvideo[height<=480][vcodec=avc1]+bestaudio/bestvideo[height<=480]+bestaudio/best[height<=480]/best";
      };
    };
  };
}
