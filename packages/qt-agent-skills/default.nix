{ inputs, runCommandLocal }:
runCommandLocal "qt-agent-skills" { } ''
  mkdir -p $out/skills
  cp ${inputs.qt-agent-skills}/LICENSE $out/
  cp -r ${inputs.qt-agent-skills}/skills/qt-{cpp,qml}-review $out/skills/
''
