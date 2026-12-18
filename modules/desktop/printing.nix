{
  den.aspects.desktop.nixos =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      host = "skogsduva";
    in
    {
      services.printing = {
        enable = true;
        startWhenNeeded = false;
        stateless = true;
        webInterface = false;
      };

      hardware.printers = {
        ensureDefaultPrinter = "Library";
        ensurePrinters = lib.singleton {
          deviceUri = "ipp://${host}/ipp/print";
          model = "everywhere";
          name = "Library";
          ppdOptions = {
            Duplex = "DuplexNoTumble";
            PageSize = "A4";
          };
        };
      };

      systemd.services.ensure-printers = {
        after = [
          "network-online.target"
          "nss-lookup.target"
        ];
        wants = [ "network-online.target" ];
        wantedBy = lib.mkForce [ ];
        requires = [ "nss-lookup.target" ];
        startAt = "*-*-* *:05:00";

        script = lib.mkBefore ''
          if ! ${lib.getExe pkgs.curl} "${host}:631" &>/dev/null; then
            echo "Cannot setup printer. Host is down."
            exit 0
          fi

          if ${lib.getExe' pkgs.cups "lpstat"} -p ${config.hardware.printers.ensureDefaultPrinter} &>/dev/null; then
            echo "Printer already configured."
            exit 0
          fi
        '';
      };
    };
}
