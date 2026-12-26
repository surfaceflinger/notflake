{ qt6Packages }:
# qt6ct's xdg dialog theme blocks on host portal calls at startup
qt6Packages.qt6ct.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [ ./no-xdg-dialogs.patch ];
})
