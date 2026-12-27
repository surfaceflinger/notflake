{
  colors,
  inputs,
  kdePackages,
  lib,
  python3,
  runCommandLocal,
  writeText,
}:
let
  palette = lib.filterAttrs (k: _: builtins.match "base0[0-9A-F]" k != null) colors;
in
runCommandLocal "kaze-icons" { nativeBuildInputs = [ python3 ]; } ''
  mkdir -p $out/share/icons
  cp -r --no-preserve=mode ${inputs.kaze-icons}/Kaze-{dark,light,twilight} $out/share/icons/
  cp -a --no-preserve=mode ${kdePackages.breeze-icons}/share/icons/breeze $out/share/icons/
  cp -a --no-preserve=mode ${kdePackages.breeze-icons}/share/icons/breeze-dark $out/share/icons/
  python3 ${./recolor.py} $out/share/icons ${writeText "kaze-palette.json" (builtins.toJSON palette)}

  sed -i 's/^Inherits=.*/Inherits=breeze-dark,breeze,hicolor/' $out/share/icons/Kaze-{dark,twilight}/index.theme
  sed -i 's/^Inherits=.*/Inherits=breeze,hicolor/' $out/share/icons/Kaze-light/index.theme
''
