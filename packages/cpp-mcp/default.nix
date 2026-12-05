{
  lib,
  stdenv,
  fetchurl,
  makeWrapper,
  nodejs,
  llvmPackages,
  gcc,
  gnumake,
  cmake,
  ninja,
  xmake,
  meson,
  bear,
  ...
}:
let
  # found through PATH by the tool subprocesses; session tools still win
  runtimeTools = [
    gcc
    gnumake
    cmake
    ninja
    xmake
    meson
    bear
    llvmPackages.libcxxClang
    llvmPackages.clang-tools
    llvmPackages.clang
    llvmPackages.clang-unwrapped
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "cpp-mcp";
  version = "1.9.1";

  src = fetchurl {
    url = "https://registry.npmjs.org/cpp-mcp/-/cpp-mcp-${finalAttrs.version}.tgz";
    hash = "sha256-PSu5R1jaOot2K3LN3C4Mfjsn0VTzOphjSYL6FOQGvTw=";
  };

  nativeBuildInputs = [ makeWrapper ];

  dontBuild = true;
  sourceRoot = "package";

  installPhase = ''
    mkdir -p $out/lib/cpp-mcp
    cp -r dist $out/lib/cpp-mcp/
    cp LICENSE $out/lib/cpp-mcp/
    # the bundled check hardcodes /usr/include; point it at the nix libc++
    substituteInPlace $out/lib/cpp-mcp/dist/index.js \
      --replace-fail '/usr/include/c++/v1/iostream' '${llvmPackages.libcxx.dev}/include/c++/v1/iostream'
    makeWrapper ${lib.getExe nodejs} $out/bin/cpp-mcp \
      --add-flags $out/lib/cpp-mcp/dist/index.js \
      --suffix PATH : ${lib.makeBinPath runtimeTools} \
      --suffix LIBRARY_PATH : ${llvmPackages.libcxx}/lib
  '';

  meta = {
    description = "MCP server for C/C++ documentation and tooling";
    homepage = "https://github.com/CHOCEK-RB/cpp-mcp";
    license = lib.licenses.mit;
    mainProgram = "cpp-mcp";
    platforms = lib.platforms.all;
  };
})
