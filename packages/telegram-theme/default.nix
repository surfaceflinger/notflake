{
  fetchFromGitHub,
  lib,
  python3,
  runCommandLocal,
  writeText,
  colors ? { },
  ...
}:
let
  catppuccinTelegram = fetchFromGitHub {
    owner = "catppuccin";
    repo = "telegram";
    rev = "25e4ddb6d16694b46ff7a90d41cce2372ab4c25b";
    hash = "sha256-j0bl2PLDtOg8PTSi9bUlFdmooiA9FgV42yBq/q+33fI=";
  };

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
      src = "${catppuccinTelegram}/src/mocha/desktop";
      palette = writeText "telegram-theme.json" (builtins.toJSON palette);
    }
    ''
      python3 ${./recolor.py} $src $out $palette
    ''
