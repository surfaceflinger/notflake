{
  lib,
  notepad-next,
  python3,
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
if palette == { } then
  notepad-next
else
  notepad-next.overrideAttrs (old: {
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ python3 ];

    postPatch = (old.postPatch or "") + ''
      python3 ${./recolor.py} ${writeText "notepad-next-colors.json" (builtins.toJSON palette)} src/languages
    '';
  })
