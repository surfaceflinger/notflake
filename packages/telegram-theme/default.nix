{
  inputs,
  lib,
  python3,
  runCommandLocal,
  writeText,
  colors,
  ...
}:
let
  palette = lib.filterAttrs (k: _: builtins.match "base0[0-9A-F]" k != null) colors;
in
runCommandLocal "telegram-theme.tdesktop-theme"
  {
    nativeBuildInputs = [ python3 ];
    src = "${inputs.catppuccin-telegram}/src/mocha/desktop";
    palette = writeText "telegram-theme.json" (builtins.toJSON palette);
  }
  ''
    python3 ${./recolor.py} $src $out $palette
  ''
