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
  version = "0.58.0";

  src = fetchFromGitHub {
    owner = "Helldez";
    repo = "BigMoeOnEdge";
    rev = "c5195a8ec807fb9d650846298e66e74336e9efe5";
    hash = "sha256-Ser+ajYswmDZSF29TJdCOPUnfbIVw8bknt/jmSf2CiU=";
  };

  llamaSrc = fetchFromGitHub {
    owner = "ggml-org";
    repo = "llama.cpp";
    rev = "7e99755453eb8bde3054c969bc737ae8c5433268";
    hash = "sha256-3tNBwg+EFbJACdrT1E7Gz9zHDLd+B0iaZc+4WScUn8k=";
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
      # fork commits BigMoeOnEdge needs beyond upstream: expert-ready hook, mmap prefetch guard, MoE cache levers
      (fetchpatch {
        name = "expert-ready-hook.patch";
        url = "https://github.com/Helldez/llama.cpp/commit/a221a8f5407ec894015ad72ecf1ebc08ff47a608.patch";
        hash = "sha256-QyK9BFBtIiPTkH8ZrHn+Zv6H/3+q7ee1KkkzKiy/arc=";
      })
      (fetchpatch {
        name = "prefetch-size-guard.patch";
        url = "https://github.com/Helldez/llama.cpp/commit/dce69bfd6548ebee4b8d4832617e5a83861f90ae.patch";
        hash = "sha256-/7uywzYwYMSutX2/9+9zNpGrnXE/ctDy4TCvkVwVFwQ=";
      })
      (fetchpatch {
        name = "moe-cache-levers.patch";
        url = "https://github.com/Helldez/llama.cpp/commit/ab5df9f52019c49b38ba74f16c204a760ab6f410.patch";
        hash = "sha256-KM7X++1L+2C3DSXE6XE9tdVNzgoK5mG3ePUuIl1mOTI=";
      })
      # nemochonk sparse attention path
      (fetchpatch {
        name = "llama-pr-35176.patch";
        url = "https://github.com/ggml-org/llama.cpp/pull/35176.patch";
        hash = "sha256-5LBGmDH3SO3/adEhDEi5cGCqc/zfA6LKu7qkSPTisds=";
      })
      # vulkan moe/bf16 matmul fixes
      (fetchpatch {
        name = "llama-pr-35244.patch";
        url = "https://github.com/ggml-org/llama.cpp/pull/35244.patch";
        hash = "sha256-Vq8r+XVROWpa6gFm0PToPFiqpcg6BsE7uiB84mc43os=";
      })
      # pr 35102 rebased: upstream moved the backend-ops tests and added a dst type check in the context
      ./patches/llama-35102-vulkan-small-k.patch
      # vulkan long-context rope range reduction
      (fetchpatch {
        name = "llama-pr-35234.patch";
        url = "https://github.com/ggml-org/llama.cpp/pull/35234.patch";
        hash = "sha256-i+12ItD1dyycfjo1HGePtjKqLnG/p4lvN0OtoSaClRA=";
      })
    ];
  };

  uiSrc = runCommandLocal "bigmoeonedge-ui-src" { } ''
    mkdir -p $out
    cp -r ${src}/ui/. $out/
  '';

  ui = buildNpmPackage {
    pname = "bigmoeonedge-ui";
    inherit version;
    src = uiSrc;
    npmDepsHash = "sha256-tzBkLfppx4AUohI6Yj+OiA704ozqxI7f+4IwbS34ysY=";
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
    "-DBMOE_BUILD_CLI=ON"
    "-DBMOE_BUILD_SERVER=ON"
    "-DBMOE_BACKEND_MODULES=ON"
    "-DGGML_VULKAN=ON"
    "-DGGML_VULKAN_SHADERC_SOURCE_DIR=${shadercSrc}"
    "-DGGML_HIP=OFF"
    "-DGGML_CUDA=OFF"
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
