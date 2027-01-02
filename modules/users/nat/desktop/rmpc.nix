{
  den.aspects.nat.provides.desktop.homeManager =
    { config, ... }:
    let
      c = config.lib.stylix.colors.withHashtag;
      tab =
        name: pane:
        ''(name: "${name}", pane: Split(direction: Vertical, panes: [(pane: Pane(${pane}), size: "100%", borders: "ALL")]))'';
    in
    {
      programs.rmpc = {
        enable = true;

        config = ''
          #![enable(implicit_some)]
          #![enable(unwrap_newtypes)]
          #![enable(unwrap_variant_newtypes)]
          (
              address: "${config.services.mpd.network.listenAddress}",
              theme: Some("stylix"),
              scrolloff: 3,
              wrap_navigation: true,
              select_current_song_on_change: true,
              ignore_leading_the: true,
              album_art: (max_size_px: (width: 200, height: 200)),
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
                  ${tab "Artists" "Artists"},
                  ${tab "Album Artists" "AlbumArtists"},
                  ${tab "Albums" "Albums"},
                  ${tab "Directories" "Directories"},
                  ${tab "Playlists" "Playlists"},
                  ${tab "Search" "Search"},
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
    };
}
