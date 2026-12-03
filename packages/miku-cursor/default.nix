{
  gawk,
  imagemagick,
  inputs,
  lib,
  stdenvNoCC,
  xcur2png,
}:
let
  # gnome 51 only renders svg cursors from cursors_scalable/
  xcursor2svg = inputs.xcursor2svg.result;
in
stdenvNoCC.mkDerivation {
  name = "miku-cursor";
  version = "unstable-${builtins.substring 0 7 inputs.miku-cursor.result.revision}";

  src = inputs.miku-cursor.result;

  nativeBuildInputs = [
    gawk
    imagemagick
    xcur2png
  ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/icons
    mv miku-cursor-linux miku-cursor
    cp -R miku-cursor $out/share/icons/

    bash ${xcursor2svg}/xcursor2svg.sh --res 64 -n $out/share/icons/miku-cursor
    # librsvg smooths embedded bitmaps unless told not to; 64 is an exact
    # multiple of the 32px pixel art
    find miku-cursor-svg-64x64/cursors_scalable -name '*.svg' -exec sed -i 's|<image |<image image-rendering="pixelated" |' {} +
    cp -R miku-cursor-svg-64x64/cursors_scalable $out/share/icons/miku-cursor/

    runHook postInstall
  '';
  meta = {
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ cafkafk ];
  };
}
