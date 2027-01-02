{ pkgs }:
pkgs.xdg-desktop-portal-luminous.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [
    ./gtk-interface-settings.patch
    ./screencast-restore-data.patch
    ./app-chooser.patch
  ];
})
