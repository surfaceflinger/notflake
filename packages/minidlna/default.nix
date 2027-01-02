{ pkgs }:
pkgs.minidlna.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [ ./cancel-notify.patch ];
  doCheck = true;
  checkPhase = ''
    $CC -I. -ffunction-sections -Wl,--gc-sections ${./test-cancel.c} getifaddr.c \
      log.o select.o upnpdescgen.o upnpglobalvars.o uuid.o -o test-cancel
    ./test-cancel
  '';
})
