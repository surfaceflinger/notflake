{
  coreutils,
  gawk,
  imagemagick,
  inputs,
  lib,
  runCommandLocal,
  stdenvNoCC,
  writeText,
  xcur2png,
}:
let
  # gnome 51 only renders svg cursors from cursors_scalable/
  xcursor2svg = inputs.xcursor2svg.result;

  src = runCommandLocal "shiina-mayuris-pixel-cursor.tar.xz" { } ''
    ${coreutils}/bin/base64 -d ${writeText "shiina-mayuris-pixel-cursor.b64" (import ./source.nix)} > $out
  '';
in
stdenvNoCC.mkDerivation {
  name = "shiina-mayuri-cursor";

  inherit src;

  nativeBuildInputs = [
    gawk
    imagemagick
    xcur2png
  ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    cd ..

    mkdir -p $out/share/icons
    mv shiina-mayuris-pixel-cursor shiina-mayuri-cursor
    cp -R shiina-mayuri-cursor $out/share/icons/

    bash ${xcursor2svg}/xcursor2svg.sh --res 64 -n $out/share/icons/shiina-mayuri-cursor
    # librsvg smooths embedded bitmaps unless told not to; 64 is an exact
    # multiple of the 32px pixel art
    find shiina-mayuri-cursor-svg-64x64/cursors_scalable -name '*.svg' -exec sed -i 's|<image |<image image-rendering="pixelated" |' {} +
    cp -R shiina-mayuri-cursor-svg-64x64/cursors_scalable $out/share/icons/shiina-mayuri-cursor/

    runHook postInstall
  '';

  meta = {
    description = "Shiina Mayuri pixel art cursor theme";
    homepage = "https://store.kde.org/p/2370399";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
  };
}
