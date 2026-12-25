{ hypridle }:
# niri reports a fully locked session through logind's LockedHint
hypridle.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [ ./locked-hint.patch ];
})
