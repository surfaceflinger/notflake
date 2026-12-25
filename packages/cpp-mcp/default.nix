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
  inputs,
  ...
}:
let
  # keep gcc as the fallback and use clang tools from the project's dev shell
  runtimeTools = [
    gcc
    gnumake
    cmake
    ninja
    xmake
    meson
    bear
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
    cp -r --no-preserve=mode ${inputs.cpp-mcp-src}/{dist,LICENSE} $out/lib/cpp-mcp/
    patch -p1 -d $out/lib/cpp-mcp < ${./module-toolchain.patch}
    makeWrapper ${lib.getExe nodejs} $out/bin/cpp-mcp \
      --add-flags $out/lib/cpp-mcp/dist/index.js \
      --suffix PATH : ${lib.makeBinPath runtimeTools} \
      --suffix LIBRARY_PATH : ${llvmPackages.libcxx}/lib

    $out/bin/cpp-mcp module-toolchain --json | ${lib.getExe nodejs} -e '
      const { host, recommended } = JSON.parse(require("node:fs").readFileSync(0, "utf8"));
      require("node:assert")(host.gcc.stdModule && host.libcxx === false && recommended === "gcc-native");
    '
  ''
