{
  fetchFromGitHub,
  lib,
  stdenvNoCC,
}:
let
  rev = "6b14b705c2cda548cf7d40d0473320ffea5bb642";
in
stdenvNoCC.mkDerivation {
  pname = "qt-agent-skills";
  version = "1.9.0";

  src = fetchFromGitHub {
    owner = "TheQtCompanyRnD";
    repo = "agent-skills";
    inherit rev;
    hash = "sha256-FJkeSVWCAhJvJjnwDCNUoS5tUSK9XTzyN4q2tTt068g=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    cp -r . $out

    runHook postInstall
  '';

  meta = {
    description = "Agent skills for Qt development";
    homepage = "https://github.com/TheQtCompanyRnD/agent-skills";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.all;
  };
}
