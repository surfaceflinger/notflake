{
  jaq,
  runCommandLocal,
  src,
}:
runCommandLocal "ponytail"
  {
    passthru.antigravity = runCommandLocal "ponytail-plugin" { nativeBuildInputs = [ jaq ]; } ''
      mkdir -p $out/rules
      jaq '{name, version, description}' ${src}/gemini-extension.json > $out/plugin.json
      cp ${src}/AGENTS.md $out/rules/AGENTS.md
      cp -r ${src}/skills $out/skills
      chmod -R u+w $out/skills
      rm -f $out/skills/plugin.json
    '';
  }
  ''
    cp -r ${src} $out
  ''
