{
  inputs,
  jaq,
  lib,
  prometheus,
  runCommandLocal,
  ...
}:
let
  datasourceUid = "skogsduva-prometheus";

  remote = [
    {
      uid = "node-exporter-full";
      src = inputs.grafana-node-exporter-full;
    }
    {
      uid = "asus-openwrt-router";
      src = inputs.grafana-asus-openwrt-router;
    }
    {
      uid = "caddy";
      src = inputs.grafana-caddy;
    }
  ];

  localDashboard = name: {
    uid = lib.removeSuffix ".yaml" (lib.removeSuffix ".yml" name);
    src = ./dashboards + "/${name}";
  };

  local =
    builtins.readDir ./dashboards
    |> lib.filterAttrs (
      name: type: type == "regular" && (lib.hasSuffix ".yaml" name || lib.hasSuffix ".yml" name)
    )
    |> builtins.attrNames
    |> map localDashboard;

  dashboards = remote ++ local;
in
runCommandLocal "grafana-dashboards"
  {
    nativeBuildInputs = [
      jaq
      prometheus.cli
    ];
    passthru.datasourceUid = datasourceUid;
  }
  ''
    mkdir $out
    ${lib.concatMapStringsSep "\n" (dashboard: ''
      uid=${lib.escapeShellArg dashboard.uid}
      jaq --from yaml --arg uid "$uid" --arg ds ${datasourceUid} -e -f ${./normalize.jq} \
        ${dashboard.src} > "$out/$uid.json"
    '') dashboards}

    jaq -ne --slurpfile overview $out/fleet-views-overview.json \
      --slurpfile host $out/fleet-views-host.json \
      --slurpfile caddy $out/fleet-services-caddy.json \
      --slurpfile deployments $out/fleet-services-deployments.json \
      --slurpfile ipfs $out/fleet-services-ipfs.json \
      --slurpfile snowflake $out/fleet-services-snowflake.json -f ${./tests.jq} > tests.json
    promtool test rules tests.json
  ''
