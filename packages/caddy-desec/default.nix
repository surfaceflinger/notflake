{ caddy, ... }:
caddy.withPlugins {
  plugins = [ "github.com/caddy-dns/desec@v1.1.1-0.20261129110204-f8129c639e76" ];
  hash = "sha256-Trp/vRPFDPghlMG2Sv/anu87uuecAMcUgesW3V+W3lE=";
}
