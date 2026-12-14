{ inputs, ... }: {
  services.caddy.virtualHosts."blahaj.pl".extraConfig = ''
    import common

    root * ${inputs.blahajpl-homepage}
    file_server
  '';
}
