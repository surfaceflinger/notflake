{
  inputs,
  lib,
  python3,
  runCommandLocal,
  writeText,
  colors ? { },
  ...
}:
let
  palette = lib.getAttrs [
    "base00"
    "base01"
    "base02"
    "base03"
    "base04"
    "base05"
    "base06"
    "base07"
    "base08"
    "base09"
    "base0A"
    "base0B"
    "base0C"
    "base0D"
    "base0E"
    "base0F"
  ] colors;
in
if colors == { } then
  { }
else
  runCommandLocal "telegram-theme.tdesktop-theme"
    {
      nativeBuildInputs = [ python3 ];
      src = "${inputs.catppuccin-telegram.result}/src/mocha/desktop";
      palette = writeText "telegram-theme.json" (builtins.toJSON palette);
    }
    ''
      python3 ${./recolor.py} $src $out $palette
    ''
