{
  lib,
  stdenv,
  applyPatches,
  buildNpmPackage,
  cmake,
  curl,
  fetchFromGitHub,
  fetchpatch,
  fetchurl,
  makeWrapper,
  ninja,
  python3,
  runCommandLocal,
  vulkan-headers,
  vulkan-loader,
  ...
}:
let
  version = "0.61.0-unstable-2026-12-31";

  src = fetchFromGitHub {
    owner = "Helldez";
    repo = "BigMoeOnEdge";
    rev = "40d3b100edfda1cc76bfc145518758a7b04d2cb3";
    hash = "sha256-3OANCxHMbXx2YoGOOogSpCEAhCFYt46teC5MlbfHD9w=";
  };

  llamaSrc = fetchFromGitHub {
    owner = "ggml-org";
    repo = "llama.cpp";
    rev = "1642219b9d39a152f273ed18627efc509affa075";
    hash = "sha256-/2UrNUS/bzQOkpM8geW2IylCHqcoEcvEEUlkk9LEgQI=";
  };

  shadercDeps = {
    shaderc = fetchurl {
      url = "https://codeload.github.com/google/shaderc/tar.gz/b64fd42c4a2a9d501c47aca5d3571f7673a5e9cc";
      hash = "sha256-sPc8L1DfXyTnj65tBPHpUTHGXqPqE/2JmKMXpdYypR8=";
    };
    glslang = fetchurl {
      url = "https://codeload.github.com/KhronosGroup/glslang/tar.gz/e1b562a8bed273a02f30b59b66a5d499793cede5";
      hash = "sha256-kHF0okcTxiAsFG8WS/gXg/H7x5yMuCGjDxjxWeuYAxI=";
    };
    spirv-tools = fetchurl {
      url = "https://codeload.github.com/KhronosGroup/SPIRV-Tools/tar.gz/ef96ed763b43b59b33b31b362f09a02b729fa1c9";
      hash = "sha256-gsYhRgg/1VhzWjFxz5fPxHkDyn02hILof5S9RIg8DwA=";
    };
    spirv-headers = fetchurl {
      url = "https://codeload.github.com/KhronosGroup/SPIRV-Headers/tar.gz/04fd3caa1e8267e4d95c806cad901181728e1006";
      hash = "sha256-OS9IAUCarZxPG3d0XxeZUv1iZOTIvQ/BvEXfpoB79tA=";
    };
  };

  shadercSrc = runCommandLocal "shaderc-sources" { } ''
    mkdir -p $out/third_party/glslang $out/third_party/spirv-tools $out/third_party/spirv-headers
    tar -xzf ${shadercDeps.shaderc} --strip-components=1 -C $out
    tar -xzf ${shadercDeps.glslang} --strip-components=1 -C $out/third_party/glslang
    tar -xzf ${shadercDeps.spirv-tools} --strip-components=1 -C $out/third_party/spirv-tools
    tar -xzf ${shadercDeps.spirv-headers} --strip-components=1 -C $out/third_party/spirv-headers
  '';

  llamaPatched = applyPatches {
    name = "llama.cpp-patched";
    src = llamaSrc;
    patches = [
      # fork commits BigMoeOnEdge needs beyond upstream, rebased onto v1.3.0 / trunk
      (fetchpatch {
        name = "expert-ready-hook.patch";
        url = "https://github.com/Helldez/llama.cpp/commit/6176106fdcbfe3cdf3928db4a614a36320255868.patch";
        hash = "sha256-K1FWhxtW+/pPTV5yrvp4cZ5/2b5D4stCnLD2+wK/4tI=";
      })
      (fetchpatch {
        name = "prefetch-size-guard.patch";
        url = "https://github.com/Helldez/llama.cpp/commit/04978683843e3580987c75669b18daa5f996af25.patch";
        hash = "sha256-/qQIJMapG00Tl/kEZZqnz+X7dF7p34I1DDAYBQYhdSk=";
      })
      # 1d12776b rebased onto trunk graph-arena changes (#31156)
      ./patches/llama-moe-device-cache.patch
      (fetchpatch {
        name = "moe-cache-empty-init.patch";
        url = "https://github.com/Helldez/llama.cpp/commit/2d0a90247778cb431c2fdeceb90ade7adc1f26be.patch";
        hash = "sha256-eea0A2lC++Pupmz3dTHbRjW8mwYD5eRBI7Dglzd6I24=";
      })
      # vulkan long-context rope range reduction
      (fetchpatch {
        name = "llama-pr-35234.patch";
        url = "https://github.com/ggml-org/llama.cpp/commit/85e66d88c3300ce969957c6f971432798b96d375.patch";
        hash = "sha256-IzNGfveuPIAzefy+v8iZEIOhsxI9UN0nN1afHprAQ8g=";
      })
      # vulkan skip empty columns in scalar mul_mat_id shaders
      (fetchpatch {
        name = "llama-pr-35994.patch";
        url = "https://github.com/ggml-org/llama.cpp/commit/d12f7056ba90548c279876dd2d6ed788eb80b719.patch";
        hash = "sha256-4zkfhuoVpiI1AUrova4F9LzEndw9OxsMb/vkTDFgkbo=";
      })
      # vulkan constant head ratio for flash attention
      (fetchpatch {
        name = "llama-pr-35990.patch";
        url = "https://github.com/ggml-org/llama.cpp/commit/dff00a749d9125df7d2e0578fd1e337b1056d63d.patch";
        hash = "sha256-owoQDi2+IE+HexyLmRMO5WCt9z2I2R9WgzMfbUdy9pM=";
      })
      # vulkan non-contiguous argmax
      (fetchpatch {
        name = "llama-pr-36239.patch";
        url = "https://github.com/ggml-org/llama.cpp/commit/b9f6bc88e78f633d7dd973b5f82844ea40bcfc25.patch";
        hash = "sha256-qLGdTv9zJQczzizYUhx62pEeaURk7jy+OSEBusDY5ac=";
      })
    ];
  };

  ui = buildNpmPackage {
    pname = "bigmoeonedge-ui";
    inherit version;
    src = "${src}/ui";
    npmDepsHash = "sha256-7XOuQ80ezryH+nHSBNOqFKsgk9e+EdEz7NqE9j/2kdM=";
    installPhase = ''
      runHook preInstall
      mkdir -p $out
      cp -r dist $out/
      runHook postInstall
    '';
  };
in
stdenv.mkDerivation {
  pname = "bigmoeonedge";
  inherit version src;

  # adapt BigMoeOnEdge for llama.cpp v1.3.0 / trunk (#988)
  patches = [
    (fetchpatch {
      name = "bmoe-pr-988.patch";
      url = "https://github.com/Helldez/BigMoeOnEdge/commit/7fe45051bc6b6cec15df1ee6b9340eb6c45cb02e.patch";
      excludes = [ "third_party/llama.cpp" ];
      hash = "sha256-cyrxGl9kb3+DTrVCc2KEFkmERengizMQAo+ySAJmjyk=";
    })
  ];

  nativeBuildInputs = [
    cmake
    makeWrapper
    ninja
    python3
  ];

  buildInputs = [
    vulkan-headers
    vulkan-loader
  ];

  postPatch = ''
    rm -rf third_party/llama.cpp
    cp -r --no-preserve=mode,ownership ${llamaPatched} third_party/llama.cpp
    mkdir -p ui
    cp -r --no-preserve=mode,ownership ${ui}/dist ui/dist
  '';

  cmakeFlags = [
    "-DBMOE_BUILD_TESTS=OFF"
    "-DBMOE_BUILD_DESKTOP=OFF"
    "-DGGML_VULKAN=ON"
    "-DGGML_VULKAN_SHADERC_SOURCE_DIR=${shadercSrc}"
  ];

  installPhase = ''
    runHook preInstall
    cmake --install . --component bmoe --prefix $out
    wrapProgram $out/bin/bmoe-server --suffix PATH : ${lib.makeBinPath [ curl ]}
    runHook postInstall
  '';

  meta = {
    description = "Run MoE models larger than device memory, streaming experts on llama.cpp";
    homepage = "https://github.com/Helldez/BigMoeOnEdge";
    license = lib.licenses.asl20;
    mainProgram = "bmoe-cli";
    platforms = lib.platforms.linux;
  };
}
