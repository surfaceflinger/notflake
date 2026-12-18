{
  lib,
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
  runCommandLocal,
  src,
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
  ];
in
runCommandLocal "cpp-mcp"
  {
    nativeBuildInputs = [ makeWrapper ];
    meta = {
      description = "MCP server for C/C++ documentation and tooling";
      homepage = "https://github.com/CHOCEK-RB/cpp-mcp";
      license = lib.licenses.mit;
      mainProgram = "cpp-mcp";
      platforms = lib.platforms.all;
    };
  }
  ''
    mkdir -p $out/lib/cpp-mcp
    cp -r ${src}/dist ${src}/LICENSE $out/lib/cpp-mcp/
    # the bundled check hardcodes /usr/include; point it at the nix libc++
    substituteInPlace $out/lib/cpp-mcp/dist/index.js \
      --replace-fail '/usr/include/c++/v1/iostream' '${llvmPackages.libcxx.dev}/include/c++/v1/iostream'
    makeWrapper ${lib.getExe nodejs} $out/bin/cpp-mcp \
      --add-flags $out/lib/cpp-mcp/dist/index.js \
      --suffix PATH : ${lib.makeBinPath runtimeTools} \
      --suffix LIBRARY_PATH : ${llvmPackages.libcxx}/lib
  ''
