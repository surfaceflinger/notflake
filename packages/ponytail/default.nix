{
  fetchFromGitHub,
  jaq,
  lib,
  runCommandLocal,
  stdenvNoCC,
}:
let
  rev = "7801d061243d7b753bad0e0b3c057cd250b11755";
  version = "5.3.3";
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "ponytail";
  inherit version;

  src = fetchFromGitHub {
    owner = "DietrichGebert";
    repo = "ponytail";
    inherit rev;
    hash = "sha256-CY0EifTY0UVc6/FPGVJjEfYEf/8QLsINQmoYYKZYh98=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    cp -r . $out

    runHook postInstall
  '';

  passthru = {
    # antigravity ignores root AGENTS.md and skips skills symlinked outside the plugin root
    antigravity = runCommandLocal "ponytail-plugin-${version}" { nativeBuildInputs = [ jaq ]; } ''
      mkdir -p $out/rules
      jaq '{name, version, description}' ${finalAttrs.src}/gemini-extension.json > $out/plugin.json
      cp ${finalAttrs.src}/AGENTS.md $out/rules/AGENTS.md
      cp -r ${finalAttrs.src}/skills $out/skills
      chmod -R u+w $out/skills
      rm -f $out/skills/plugin.json
    '';
  };

  meta = {
    description = "Lazy senior dev mode for AI agents";
    homepage = "https://github.com/DietrichGebert/ponytail";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
  };
})
