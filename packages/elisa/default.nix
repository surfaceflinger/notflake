{
  cmake,
  ffmpeg,
  inputs,
  kdePackages,
  kissfftFloat,
  ninja,
  pkg-config,
  pipewire,
  sdl3,
  stdenv,
  ...
}:
let
  dragonMediaBackend = stdenv.mkDerivation {
    pname = "dragon-media-backend";
    version = "unstable-${builtins.substring 0 7 inputs.dragon-media-backend.result.revision}";

    src = inputs.dragon-media-backend.result;

    nativeBuildInputs = [
      cmake
      ninja
      pkg-config
      kdePackages.extra-cmake-modules
    ];

    buildInputs = [
      kdePackages.qtbase
      kdePackages.qtdeclarative
      kdePackages.kio
      kdePackages.kcoreaddons
      kdePackages.ki18n
      kdePackages.qcoro
      sdl3
      ffmpeg
      pipewire
      kissfftFloat
    ];

    cmakeFlags = [ "-DBUILD_TESTING=OFF" ];

    dontWrapQtApps = true;
  };
in
kdePackages.elisa.overrideAttrs (old: {
  version = "unstable-${builtins.substring 0 7 inputs.elisa.result.revision}";
  src = inputs.elisa.result;

  buildInputs = (old.buildInputs or [ ]) ++ [ dragonMediaBackend ];
})
