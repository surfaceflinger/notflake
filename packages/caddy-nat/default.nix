{ caddy, ... }:
caddy.withPlugins {
  plugins = [
    "github.com/caddy-dns/desec@v1.1.1-0.20261129110204-f8129c639e76"
    "github.com/mpilhlt/caddy-conneg@v0.1.9-0.20261214154929-d8947d00f024"
  ];
  hash = "sha256-6+Oerb8dr3gZM31GVynJ7xPO9j3ljLg6bj+oQHkrkl8=";
}
