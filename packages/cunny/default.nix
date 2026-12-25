{ inputs, runCommandLocal }:
runCommandLocal "cunny" { } ''
  for variant in ds soft; do
    install -Dm444 -t "$out/share/mpv-shaders/CuNNy/$variant" ${inputs.cunny}/mpv/"$variant"/*.glsl
  done
''
