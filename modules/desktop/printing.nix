{
  den.aspects.desktop.nixos =
    { pkgs, ... }:
    let
      host = "skogsduva";
      printer = "Library";
    in
    {
      services.printing = {
        enable = true;
        startWhenNeeded = false;
        stateless = true;
        webInterface = false;
        # cupsd runs with -l even when started at boot
        extraConf = ''
          IdleExitTimeout 0
          PreserveJobFiles No
          PreserveJobHistory No
        '';
      };

      # keep cups available when the remote printer is unreachable at boot
      systemd.services.ensure-printers = {
        after = [
          "cups.service"
          "network-online.target"
          "nss-lookup.target"
          "tailscaled.service"
        ];
        wants = [ "network-online.target" ];
        wantedBy = [
          "cups.service"
          "multi-user.target"
        ];
        requires = [
          "cups.service"
          "nss-lookup.target"
        ];
        startAt = "*-*-* *:05:00";
        path = [
          pkgs.cups
          pkgs.curl
        ];

        script = ''
          if [[ $(LC_ALL=C lpstat -d) == "system default destination: ${printer}" ]]; then
            exit 0
          fi

          curl --max-time 5 --silent --show-error --fail "http://${host}:631/" >/dev/null || exit 0
          if ! lpstat -p ${printer} &>/dev/null; then
            lpadmin -p ${printer} -E -m everywhere \
              -o 'Duplex=DuplexNoTumble' -o 'PageSize=A4' \
              -v "ipp://${host}/ipp/print"
          fi
          lpadmin -d ${printer}
        '';
      };
    };
}
