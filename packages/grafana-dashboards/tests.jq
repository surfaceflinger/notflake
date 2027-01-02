def check($dashboard; $id; $ref; $time; $expected):
  (($dashboard[0].panels[] | select(.id == $id) | .targets[] | select(.refId == $ref and .expr))
    // error("missing panel \($id) target \($ref)")) as $target
  | {
    # grafana's minimum rate window spans four scrapes
    expr: ($target.expr | split("$__rate_interval") | join(if $target.interval == "1m" then "4m" else "40s" end)),
    eval_time: $time,
    exp_samples: (if ($expected | type) == "number" then [{labels: "{}", value: $expected}] else $expected end)
  };

def check($dashboard; $id; $time; $expected):
  check($dashboard; $id; "A"; $time; $expected);

{
  evaluation_interval: "10s",
  tests: [{
    interval: "24h",
    input_series: [
      {series: "node_filesystem_avail_bytes{fstype=\"zfs\",mountpoint=\"/home\"}", values: "101 100"},
      {series: "node_filesystem_avail_bytes{fstype=\"ext4\",mountpoint=\"/slow\"}", values: "5001 5000"},
      {series: "node_filesystem_avail_bytes{fstype=\"zfs\",mountpoint=\"/log\"}", values: "1 2"},
      {series: "node_memory_MemTotal_bytes{host=\"server\"}", values: "16 16"},
      {series: "node:memory_available_with_arc_bytes{host=\"server\"}", values: "8 8"},
      {series: "node:memory_available_with_arc_bytes{host=\"asleep\"}", values: "12 12"},
      {series: "node_memory_MemTotal_bytes{host=\"resuming\"}", values: "_ 8"},
      {series: "node_hwmon_fan_rpm{host=\"$host\",sensor=\"fan1\"}", values: "1200 0"},
      {series: "caddy_http_requests_total{host=\"a\",exported_host=\"site.test\"}", values: "0 10"},
      {series: "caddy_http_requests_total{host=\"b\",exported_host=\"site.test\"}", values: "0 20"},
      {series: "caddy_http_requests_total{host=\"a\",exported_host=\"_other\"}", values: "0 30"},
      {series: "node_systemd_unit_state{host=\"$host\",name=\"a.service\",state=\"active\"}", values: "1 1"},
      {series: "node_systemd_unit_state{host=\"$host\",name=\"a.service\",state=\"failed\"}", values: "0 0"},
      {series: "node_systemd_unit_state{host=\"$host\",name=\"b.service\",state=\"active\"}", values: "0 0"},
      {series: "node_systemd_unit_state{host=\"$host\",name=\"b.service\",state=\"failed\"}", values: "1 1"},
      {series: "up{job=\"node\"}", values: "1 0"}
    ],
    promql_expr_test: [
      check($overview; 5; "24h"; 0.5),
      check($overview; 9; "24h"; 100),
      check($overview; 23; "24h"; [{labels: "{fstype=\"zfs\",mountpoint=\"/home\"}", value: 100}]),
      check($host; 59; "24h"; [{labels: "{state=\"active\"}", value: 1}, {labels: "{state=\"failed\"}", value: 1}]),
      check($host; 63; "24h"; [{labels: "node_hwmon_fan_rpm{host=\"$host\",sensor=\"fan1\"}", value: 0}]),
      check($host; 69; "24h"; []),
      check($caddy; 8; "24h"; 1),
      check($overview; 1; "24h"; 0),
      check($overview; 2; "24h"; 1)
    ]
  }, {
    # the first scrape after the daily boundary contains a reboot, an OOM kill and a connection
    input_series: [
      {series: "node_boot_time_seconds{host=\"$host\"}", values: "100 200x8639"},
      {series: "node_vmstat_oom_kill{host=\"$host\"}", values: "1 2 stale"},
      {series: "ipfs_bitswap_recv_all_blocks_bytes_sum{host=\"$host\"}", values: "100 200 stale"},
      {series: "ipfs_bitswap_sent_all_blocks_bytes_sum{host=\"$host\"}", values: "50 10 stale"},
      {series: "ipfs_bitswap_recv_dup_blocks_bytes_sum{host=\"$host\"}", values: "4 29 stale"},
      {series: "tor_snowflake_proxy_connections_total{host=\"$host\",country=\"??\"}", values: "10 11x8639"},
      {series: "tor_snowflake_proxy_connection_timeouts_total{host=\"$host\"}", values: "10x1 11x8638"}
    ],
    promql_expr_test: [
      check($host; (12, 28); "0s"; []),
      check($overview; 3; "0s"; []),
      check($host; 12; "24h"; [{labels: "{host=\"$host\"}", value: 1}]),
      check($overview; 3; "24h"; 1),
      check($host; 28; ("12h", "24h"); 1),
      check($ipfs; (45, 46); "0s"; []),
      check($ipfs; 45; "24h"; 100),
      check($ipfs; 45; "B"; "24h"; 10),
      check($ipfs; 46; "24h"; 0.25),
      check($snowflake; 3; "24h"; 0.5),
      check($snowflake; 3; "24h10s"; 0),
      check($snowflake; 3; "24h20s"; [])
    ]
  }, {
    input_series: [
      {series: "node_memory_MemTotal_bytes{host=\"$host\"}", values: "16x2"},
      {series: "node_memory_MemFree_bytes{host=\"$host\"}", values: "1x2"},
      {series: "node_memory_Cached_bytes{host=\"$host\"}", values: "2 2 stale"},
      {series: "node_memory_Buffers_bytes{host=\"$host\"}", values: "1x2"},
      {series: "node_memory_SReclaimable_bytes{host=\"$host\"}", values: "1x2"},
      {series: "node_zfs_arc_size{host=\"$host\"}", values: "_ 3 3"}
    ],
    promql_expr_test: [
      check($host; 23; "B"; "0s"; [{labels: "{host=\"$host\"}", value: 11}]),
      check($host; 23; "B"; "10s"; [{labels: "{host=\"$host\"}", value: 8}]),
      check($host; 23; "B"; "20s"; [])
    ]
  }, {
    # the proxy's hourly reports can land one scrape past the hour
    input_series: [
      {series: "tor_snowflake_proxy_traffic_inbound_bytes_total{host=\"$host\"}", values: "0 3600x359 10800"},
      {series: "tor_snowflake_proxy_traffic_outbound_bytes_total{host=\"$host\"}", values: "7200 10800x359 3600"},
      {series: "tor_snowflake_proxy_connections_total{host=\"$host\",country=\"??\"}", values: "1x360 2 stale"},
      {series: "tor_snowflake_proxy_connection_timeouts_total{host=\"$host\"}", values: "3x360 6x359"}
    ],
    promql_expr_test: [
      check($snowflake; (1, 2, 7, 8, 30, 31); "0s"; []),
      check($snowflake; (30, 31); "B"; "0s"; []),
      check($snowflake; 30; "1h"; 3600000),
      check($snowflake; 7; "1h10s"; 2000),
      check($snowflake; 8; "1h10s"; 1000),
      check($snowflake; 30; "B"; "1h10s"; 3600000),
      check($snowflake; 31; "B"; "1h10s"; 7200000),
      check($snowflake; (1, 2); "1h"; 0),
      check($snowflake; 32; "2h"; 1),
      check($snowflake; 2; "2h"; 3),
      check($snowflake; (3, 16); "1h"; []),
      check($snowflake; (3, 16); "1h10s"; 0.25)
    ]
  }, {
    # caddy errors and snowflake successes only appear after their first event
    input_series: [
      {series: "caddy_http_requests_total{exported_host=\"_other\"}", values: "_ 1 2 4+2x4"},
      {series: "caddy_http_request_duration_seconds_count{exported_host=\"_other\",code=\"200\"}", values: "_ 1+1x6"},
      {series: "caddy_http_request_duration_seconds_count{exported_host=\"_other\",code=\"503\"}", values: "_x3 1+1x4"},
      {series: "caddy_http_request_errors_total{exported_host=\"_other\"}", values: "_x3 1+1x4"},
      {series: "tor_snowflake_proxy_connection_timeouts_total{host=\"$host\"}", values: "_ 0 0 1 1"},
      {series: "tor_snowflake_proxy_connections_total{host=\"$host\",country=\"??\"}", values: "_x4 1"}
    ],
    promql_expr_test: [
      check($caddy; (2, 5, 8); "0s"; []),
      check($caddy; (2, 5); "10s"; []),
      check($caddy; (2, 5, 8); "20s"; 0),
      check($caddy; (2, 5); "30s"; []),
      check($caddy; (2, 5); "1m10s"; 0.1),
      check($snowflake; 2; "30s"; 1),
      check($snowflake; (3, 16); "20s"; []),
      check($snowflake; (3, 16); "30s"; 0),
      check($snowflake; (3, 16); "40s"; [])
    ]
  }, {
    # a laptop resumes for two scrapes with one idle core and one evenly split across all eight modes
    interval: "1m",
    input_series: [
      (("user", "nice", "system", "idle", "iowait", "irq", "softirq", "steal") as $mode |
        {series: "node_cpu_seconds_total{job=\"node-laptop\",host=\"$host\",cpu=\"0\",mode=\"\($mode)\"}",
         values: (if $mode == "idle" then "_ _ 100 160 stale" else "_ _ 100 100 stale" end)},
        {series: "node_cpu_seconds_total{job=\"node-laptop\",host=\"$host\",cpu=\"1\",mode=\"\($mode)\"}", values: "_ _ 100 107.5 stale"}),
      {series: "node_cpu_seconds_total{job=\"node-lowpower\",host=\"vacuum\",cpu=\"0\",mode=\"idle\"}", values: "100+22.5x4"},
      {series: "node_cpu_seconds_total{job=\"node-lowpower\",host=\"vacuum\",cpu=\"0\",mode=\"user\"}", values: "100+37.5x4"}
    ],
    promql_expr_test: [
      check($host; 2; ("2m", "4m"); []),
      check($host; 2; "3m"; 43.75),
      check($host; 17; "3m"; [{labels: "{cpu=\"0\"}", value: 0}, {labels: "{cpu=\"1\"}", value: 87.5}]),
      check($host; 7; "3m"; 0.0625),
      check($host; 105; "3m"; 6.25),
      check($overview; 12; "3m"; [{labels: "{host=\"$host\"}", value: 43.75}, {labels: "{host=\"vacuum\"}", value: 62.5}]),
      check($overview; 4; "3m"; 0.5),
      check($overview; 4; "4m"; 0.625)
    ]
  }, {
    # a flat counter on one host cannot establish the rate of another host's first error
    input_series: [
      {series: "caddy_http_requests_total{host=\"a\",exported_host=\"_other\"}", values: "20+3x3"},
      {series: "caddy_http_request_duration_seconds_count{host=\"a\",exported_host=\"_other\",code=\"502\"}", values: "9x2 12"},
      {series: "caddy_http_request_duration_seconds_count{host=\"b\",exported_host=\"_other\",code=\"502\"}", values: "_ _ 1 stale"},
      {series: "caddy_http_request_errors_total{host=\"a\",exported_host=\"_other\"}", values: "9x2 12"},
      {series: "caddy_http_request_errors_total{host=\"b\",exported_host=\"_other\"}", values: "_ _ 1 stale"}
    ],
    promql_expr_test: [
      check($caddy; (2, 5); "10s"; 0),
      check($caddy; (2, 5, 13, 15); "20s"; []),
      check($caddy; (2, 5); "30s"; 0.1),
      check($caddy; 13; "30s"; [{labels: "{code=\"502\"}", value: 0.1}]),
      check($caddy; 15; "30s"; [{labels: "{exported_host=\"_other\"}", value: 0.1}])
    ]
  }, {
    interval: "10s",
    input_series: [
      {series: "up{job=\"comin\",host=\"a\"}", values: "1x5"},
      {series: "up{job=\"comin\",host=\"b\"}", values: "1x5"},
      {series: "comin_last_eval_failed{job=\"comin\",host=\"a\"}", values: "1x5"},
      {series: "comin_last_eval_failed{job=\"comin\",host=\"b\"}", values: "0x5"},
      {series: "comin_last_build_failed{job=\"comin\",host=\"a\"}", values: "1x5"},
      {series: "comin_last_build_failed{job=\"comin\",host=\"b\"}", values: "0x5"},
      {series: "comin_last_deployment_failed{job=\"comin\",host=\"a\"}", values: "0x5"},
      {series: "comin_last_deployment_failed{job=\"comin\",host=\"b\"}", values: "1x5"},
      {series: "comin_last_fetch_failed{job=\"comin\",host=\"a\",remote_name=\"origin\"}", values: "1x5"},
      {series: "comin_last_fetch_failed{job=\"comin\",host=\"b\",remote_name=\"origin\"}", values: "0x5"},
      {series: "comin_need_to_reboot{job=\"comin\",host=\"a\"}", values: "1x5"},
      {series: "comin_need_to_reboot{job=\"comin\",host=\"b\"}", values: "1x5"},
      {series: "comin_is_suspended{job=\"comin\",host=\"a\"}", values: "0x5"},
      {series: "comin_is_suspended{job=\"comin\",host=\"b\"}", values: "0x5"},
      {series: "comin_fetch_count{job=\"comin\",host=\"a\",remote_name=\"origin\",status=\"succeeded\"}", values: "0+1x4"}
    ],
    promql_expr_test: [
      check($deployments; 1; "40s"; 2),
      check($deployments; 2; "40s"; 1),
      check($deployments; 3; "40s"; 1),
      check($deployments; 4; "40s"; 1),
      check($deployments; 5; "40s"; 2),
      check($deployments; 6; "40s"; 0),
      check($deployments; 8; "40s"; [{labels: "{host=\"a\",status=\"succeeded\"}", value: 4}])
    ]
  }]
}
