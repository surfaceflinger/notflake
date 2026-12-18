{
  den.aspects.desktop.homeManager =
    { config, ... }:
    let
      c = config.lib.stylix.colors.withHashtag;
    in
    {
      programs.rmpc = {
        enable = true;

        config = ''
          #![enable(implicit_some)]
          #![enable(unwrap_newtypes)]
          #![enable(unwrap_variant_newtypes)]
          (
              address: "/run/user/${toString config.home.uid}/mpd.sock",
              theme: Some("stylix"),
              enable_mouse: true,
              scrolloff: 3,
              wrap_navigation: true,
              select_current_song_on_change: true,
              ignore_leading_the: true,
              album_art: (
                  method: Auto,
                  max_size_px: (width: 200, height: 200),
                  vertical_align: Center,
                  horizontal_align: Center,
              ),
              artists: (
                  album_display_mode: SplitByDate,
                  album_sort_by: Date,
                  album_date_tags: [Date],
              ),
              browser_song_sort: [Disc, Track, Artist, Title],
              tabs: [
                  (
                      name: "Queue",
                      pane: Split(
                          direction: Horizontal,
                          panes: [
                              (
                                  size: "35%",
                                  borders: "ALL",
                                  pane: Pane(AlbumArt),
                              ),
                              (
                                  size: "65%",
                                  pane: Split(
                                      direction: Vertical,
                                      panes: [
                                          (
                                              size: "3",
                                              borders: "ALL",
                                              pane: Split(
                                                  direction: Horizontal,
                                                  panes: [
                                                      (size: "1", pane: Pane(Empty())),
                                                      (size: "100%", pane: Pane(QueueHeader())),
                                                  ],
                                              ),
                                          ),
                                          (
                                              size: "100%",
                                              borders: "ALL",
                                              pane: Split(
                                                  direction: Horizontal,
                                                  panes: [
                                                      (size: "1", pane: Pane(Empty())),
                                                      (size: "100%", pane: Pane(Queue)),
                                                  ],
                                              ),
                                          ),
                                      ],
                                  ),
                              ),
                          ],
                      ),
                  ),
                  (
                      name: "Artists",
                      borders: "ALL",
                      pane: Split(
                          size: "100%",
                          direction: Vertical,
                          panes: [
                              (pane: Pane(Artists), size: "100%", borders: "ALL"),
                          ],
                      ),
                  ),
                  (
                      name: "Album Artists",
                      borders: "ALL",
                      pane: Split(
                          size: "100%",
                          direction: Vertical,
                          panes: [
                              (pane: Pane(AlbumArtists), size: "100%", borders: "ALL"),
                          ],
                      ),
                  ),
                  (
                      name: "Albums",
                      borders: "ALL",
                      pane: Split(
                          size: "100%",
                          direction: Vertical,
                          panes: [
                              (pane: Pane(Albums), size: "100%", borders: "ALL"),
                          ],
                      ),
                  ),
                  (
                      name: "Directories",
                      borders: "ALL",
                      pane: Split(
                          size: "100%",
                          direction: Vertical,
                          panes: [
                              (pane: Pane(Directories), size: "100%", borders: "ALL"),
                          ],
                      ),
                  ),
                  (
                      name: "Playlists",
                      borders: "ALL",
                      pane: Split(
                          size: "100%",
                          direction: Vertical,
                          panes: [
                              (pane: Pane(Playlists), size: "100%", borders: "ALL"),
                          ],
                      ),
                  ),
                  (
                      name: "Search",
                      borders: "ALL",
                      pane: Split(
                          size: "100%",
                          direction: Vertical,
                          panes: [
                              (pane: Pane(Search), size: "100%", borders: "ALL"),
                          ],
                      ),
                  ),
              ],
          )
        '';

        themes.stylix = ''
          #![enable(implicit_some)]
          #![enable(unwrap_newtypes)]
          #![enable(unwrap_variant_newtypes)]
          (
              background_color: "${c.base00}",
              text_color: "${c.base05}",
              header_background_color: "${c.base01}",
              modal_background_color: "${c.base01}",
              modal_backdrop: true,
              browser_column_widths: [22, 34, 44],
              symbols: (
                  song: "♪",
                  dir: "▸",
                  playlist: "☰",
                  marker: "▸",
                  ellipsis: "…",
                  song_style: None,
                  dir_style: None,
                  playlist_style: None,
              ),
              tab_bar: (
                  active_style: (fg: "${c.base00}", bg: "${c.base0D}", modifiers: "Bold"),
                  inactive_style: (fg: "${c.base04}", bg: "${c.base01}"),
              ),
              highlighted_item_style: (fg: "${c.base05}", bg: "${c.base02}", modifiers: "Bold"),
              current_item_style: (fg: "${c.base00}", bg: "${c.base0D}", modifiers: "Bold"),
              borders_style: (fg: "${c.base03}"),
              highlight_border_style: (fg: "${c.base0D}"),
              progress_bar: (
                  symbols: ["█", "█", "█", " ", "█"],
                  track_style: (fg: "${c.base03}", bg: "${c.base00}"),
                  elapsed_style: (fg: "${c.base0D}", bg: "${c.base00}"),
                  thumb_style: (fg: "${c.base0C}", bg: "${c.base00}"),
              ),
              scrollbar: (
                  symbols: ["│", "█", "▲", "▼"],
                  track_style: (fg: "${c.base03}"),
                  ends_style: (),
                  thumb_style: (fg: "${c.base0D}"),
              ),
          )
        '';
      };

      services.mpdris2-rs = {
        enable = true;
        host = "/run/user/${toString config.home.uid}/mpd.sock";
      };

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
    };
}
