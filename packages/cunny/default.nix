{
  inputs,
  lib,
  stdenvNoCC,
}:
stdenvNoCC.mkDerivation {
  pname = "cunny";
  version = "unstable-${builtins.substring 0 7 inputs.cunny.result.revision}";

  src = inputs.cunny.result;

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/mpv-shaders
    cp -r mpv $out/share/mpv-shaders/CuNNy

    runHook postInstall
  '';

  meta = {
    description = "CNN-based realtime upscaling shaders for mpv";
    homepage = "https://github.com/funnyplanter/CuNNy";
    license = lib.licenses.lgpl3Only;
    platforms = lib.platforms.all;
  };
}
