def prometheus: { type: "prometheus", uid: $ds };
def placeholder: type == "string" and test("^[$][{](?i:ds_prometheus|datasource)[}]$");

def fleetVar:
  {
    type: "query",
    datasource: prometheus,
    refresh: 1,
    sort: 1,
    hide: 0,
    multi: false,
    includeAll: false
  } + .
  | if (.query | type) == "string" then
      .query = { query: .query, refId: "PrometheusVariableQueryEditor-VariableQuery" }
    else . end;

def fleetPanel:
  if .type == "row" then { collapsed: false, panels: [] } + .
  else
    .datasource //= prometheus
    | .fieldConfig.overrides //= []
    | if (.fieldConfig.defaults.thresholds | type) == "object" then
        .fieldConfig.defaults.thresholds.mode //= "absolute"
      else . end
    | (.fieldConfig.overrides[]?.properties[]? | select(.id == "thresholds" and (.value | type) == "object")).value.mode //= "absolute"
    | if (.targets | type) == "array" and (.targets | length) == 1 then .targets[0].refId //= "A" else . end
    | if .type == "table" then
        .targets[].format //= "table"
        | .options |= ({ showHeader: true, cellHeight: "sm" } + (. // {}))
      else . end
    | if .type == "stat" or .type == "gauge" or .type == "bargauge" or .type == "table" then
        (.targets[] | select(.range != true)) |= ({ instant: true } + .)
      else . end
    | if .type == "stat" or .type == "gauge" or .type == "bargauge" then
        (any(.targets[]?; .range == true) | if . then "last" else "lastNotNull" end) as $calc
        | .options.reduceOptions |= ({ calcs: [$calc], fields: "", values: false } + (. // {}))
        # grafana colors empty results using the first threshold
        | .fieldConfig.defaults.mappings += [{
            type: "special", options: { match: "null+nan", result: { text: "No data", color: "gray" } }
          }]
      else . end
  end;

def fleetDefaults: {
  timezone: "browser",
  refresh: "30s",
  time: { from: "now-6h", to: "now" },
  schemaVersion: 39,
  graphTooltip: 1,
  editable: true
};

walk(
  if type == "object" then
    (if (.datasource | placeholder) then .datasource = prometheus else . end)
    | if (.uid | placeholder) then .uid = $ds else . end
  else . end
)
| if (.templating.list | type) == "array" then
    .templating.list |= map(select((.type == "datasource" and (.name | test("^(?i:ds_prometheus|datasource)$"))) | not))
  else . end
| del(.__inputs, .__requires, .id, .version)
| .uid = $uid
| if ($uid | startswith("fleet-")) then
    fleetDefaults + .
    | (if (.templating.list | type) == "array" then .templating.list[] |= fleetVar else . end)
    | .panels[] |= fleetPanel
  elif $uid == "asus-openwrt-router" then
    (.panels[].targets[]? | select(.expr == "sum(wifi_stations)")).expr =
      "sum(wifi_stations{instance=~\"$node:$port\",job=~\"$job\"})"
  else . end
# laptops and vacuums are scraped once a minute
| if $uid == "fleet-views-host" or $uid == "fleet-views-overview" or $uid == "node-exporter-full" then
    walk(if type == "object" and ((.expr // "") | contains("$__rate_interval"))
         then .interval = "1m" else . end)
  else . end
| if any(.. | strings; test("[$][{][Dd][Ss]_")) then error("unresolved datasource placeholder") else . end
| select((.title | type) == "string" and .title != "" and (.panels | type) == "array")
