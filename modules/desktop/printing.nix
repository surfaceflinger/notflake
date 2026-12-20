{
  den.aspects.desktop.nixos =
    { lib, pkgs, ... }:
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
      };

      # hardware.printers would run lpadmin from cups.service's postStart and fail the
      # service whenever the remote printer is unreachable at boot.
      systemd.services.cups.postStart = lib.mkForce "";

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

        script = ''
          if ! ${lib.getExe pkgs.curl} --max-time 5 --silent --show-error --fail "http://${host}:631/" >/dev/null; then
            echo "Cannot setup printer. Host is down."
            exit 0
          fi

          if ${lib.getExe' pkgs.cups "lpstat"} -p ${printer} &>/dev/null; then
            echo "Printer already configured."
          else
            ${lib.getExe' pkgs.cups "lpadmin"} -p ${printer} -E -m everywhere \
              -o 'Duplex=DuplexNoTumble' -o 'PageSize=A4' \
              -v "ipp://${host}/ipp/print"
          fi

          ${lib.getExe' pkgs.cups "lpadmin"} -d ${printer}
        '';
      };
    };
}
