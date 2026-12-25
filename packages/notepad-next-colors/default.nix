{
  lib,
  notepad-next,
  python3,
  writeText,
  colors,
  ...
}:
let
  palette = lib.filterAttrs (k: _: builtins.match "base0[0-9A-F]" k != null) colors;
in
notepad-next.overrideAttrs (old: {
  nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ python3 ];

  postPatch = (old.postPatch or "") + ''
    python3 ${./recolor.py} ${writeText "notepad-next-colors.json" (builtins.toJSON palette)} src
  '';
})
