{
  inputs,
  jaq,
  runCommandLocal,
}:
runCommandLocal "ponytail"
  {
    passthru.antigravity = runCommandLocal "ponytail-plugin" { nativeBuildInputs = [ jaq ]; } ''
      mkdir -p $out/{rules,skills}
      jaq '{name, version, description}' ${inputs.ponytail}/gemini-extension.json > $out/plugin.json
      cp ${inputs.ponytail}/AGENTS.md $out/rules/AGENTS.md
      cp -r ${inputs.ponytail}/skills/*/ $out/skills/
    '';
  }
  ''
    mkdir -p $out/hooks
    cp -r ${inputs.ponytail}/{.opencode,skills,AGENTS.md,package.json,LICENSE} $out/
    cp ${inputs.ponytail}/hooks/ponytail-{config,instructions}.js $out/hooks/
  ''
