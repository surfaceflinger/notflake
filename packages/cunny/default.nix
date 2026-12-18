{ runCommandLocal, src }:
runCommandLocal "cunny" { } ''
  mkdir -p $out/share/mpv-shaders
  cp -r ${src}/mpv $out/share/mpv-shaders/CuNNy
''
