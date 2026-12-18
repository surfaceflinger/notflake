{ runCommandLocal, src }:
runCommandLocal "qt-agent-skills" { } ''
  cp -r ${src} $out
''
