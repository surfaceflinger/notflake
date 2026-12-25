{
  den.aspects.jattelik.nixos = {
    services.soju = {
      enable = true;
      listen = [ "irc+insecure://:6667" ];
    };
  };
}
