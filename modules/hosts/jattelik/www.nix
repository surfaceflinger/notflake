{ root, self, ... }: {
  den.aspects.jattelik.nixos = { config, pkgs, ... }: {
    age.secrets.caddy-desec-jattelik.file = root + "/secrets/caddy-desec-jattelik.age";
    systemd.services.caddy.restartTriggers = [ config.age.secrets.caddy-desec-jattelik.file ];

    services.caddy = {
      openFirewall = true;
      environmentFile = config.age.secrets.caddy-desec-jattelik.path;
      package = self.packages.${pkgs.stdenv.hostPlatform.system}.caddy-desec;
      globalConfig = ''
        dns desec {
          token {env.DESEC_API_TOKEN}
        }
        cert_issuer acme https://acme-v02.api.letsencrypt.org/directory {
          profile shortlived
          dns
          propagation_delay 10m
        }
        ech ech.natalia.ovh

        # tls policy follows sni while routing follows the host header
        servers :443 {
          strict_sni_host on
        }
      '';
      extraConfig = ''
        (personal-site) {
          header {
            ?Permissions-Policy interest-cohort=()
            ?X-Content-Type-Options nosniff
            ?X-Frame-Options DENY
          }

          encode zstd gzip

          @pages path_regexp page ^/(?:(contact|blog|blog/[^/.?#]+)/?)?$
          @md_files path *.md

          # RFC 9110 Accept negotiation in CEL so stock Caddy needs no custom plugin (tested in surfaceflinger/natalia.ovh).
          @markdown <<CEL
            cel.bind(chunks, {http.request.header.Accept}.lowerAscii().split(r'\\')
                .map(part, part.replace(r'\"', '_')).join('_').split('"'),
            chunks.size() % 2 == 1 &&
            cel.bind(media, lists.range(chunks.size()).filter(i, i % 2 == 0).map(i, chunks[i]).join('_').split(",")
                .map(item, item.split(";").map(part, part.trim()))
                .map(parts, cel.bind(q, parts.filter(p, p.split("=")[0].trim() == "q"), {
                    "mime": parts[0],
                    "weight": q.size() == 0 ? 1.0 :
                        q.size() == 1 && q[0].matches(r'^q=(0(\.[0-9]{0,3})?|1(\.0{0,3})?)$')
                        ? double(q[0].substring(2)) : -1.0
                })),
                cel.bind(html, media.exists(m, m.mime == "text/html") ? "text/html" :
                               media.exists(m, m.mime == "text/*") ? "text/*" : "*/*",
                    media.all(m, m.weight >= 0.0) &&
                    media.exists(m, m.mime == "text/markdown" && m.weight > 0.0 &&
                        media.all(h, h.mime != html || h.weight <= m.weight))
                )
            ))
            CEL

          route {
            route @pages {
              header {
                +Vary "Accept"
                >Link "</llms.txt>; rel=\"alternate\"; type=\"text/plain\""
              }
              map {path} {markdown_path} {
                / /index.md
                default /{re.page.1}.md
              }
              rewrite @markdown {markdown_path}
            }
            header @md_files >Content-Type "text/markdown; charset=utf-8"
            rewrite * /natalia.ovh{uri}
            reverse_proxy https://surfaceflinger.github.io {
              header_up Host surfaceflinger.github.io
              header_down -Strict-Transport-Security
              header_down Location ^(https?://[^/]+)?/natalia\.ovh(?:/|$) /
            }
          }
        }
      '';
      virtualHosts = {
        "www.blahaj.pl".extraConfig = ''
          import common

          redir https://blahaj.pl{uri}
        '';
        "www.natalia.ovh, nekopon.pl, www.nekopon.pl".extraConfig = ''
          import common

          redir https://natalia.ovh{uri}
        '';
        "http://natalia.ovh".extraConfig = "import personal-site";
        "https://natalia.ovh".extraConfig = ''
          tls {
            protocols tls1.2 tls1.3
          }

          header >Strict-Transport-Security "max-age=31536000; includeSubDomains; preload"
          import personal-site
        '';
      };
    };
  };
}
