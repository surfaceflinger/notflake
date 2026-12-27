{ pcmanfm-qt, ... }:
pcmanfm-qt.overrideAttrs (old: {
  postInstall = (old.postInstall or "") + ''
    rm $out/share/applications/pcmanfm-qt-desktop-pref.desktop
  '';
})
