# castai-db-proxy

![Version: 0.45.0](https://img.shields.io/badge/Version-0.45.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square)

CAST AI database proxy cache deployment.

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| affinity | object | `{"nodeAffinity":{"preferredDuringSchedulingIgnoredDuringExecution":[{"preference":{"matchExpressions":[{"key":"provisioner.cast.ai/managed-by","operator":"In","values":["cast.ai"]}]},"weight":100}],"requiredDuringSchedulingIgnoredDuringExecution":{"nodeSelectorTerms":[{"matchExpressions":[{"key":"kubernetes.io/os","operator":"NotIn","values":["windows"]},{"key":"kubernetes.io/arch","operator":"In","values":["amd64","arm64"]}]}]}},"podAffinity":{"preferredDuringSchedulingIgnoredDuringExecution":[{"podAffinityTerm":{"labelSelector":{"matchExpressions":[{"key":"app.kubernetes.io/name","operator":"In","values":["APP_NAME"]},{"key":"app.kubernetes.io/component","operator":"In","values":["pooling"]}]},"topologyKey":"topology.kubernetes.io/zone"},"weight":100}]},"podAntiAffinity":{"requiredDuringSchedulingIgnoredDuringExecution":[{"labelSelector":{"matchExpressions":[{"key":"app.kubernetes.io/name","operator":"In","values":["APP_NAME"]},{"key":"app.kubernetes.io/component","operator":"In","values":["proxy"]}]},"topologyKey":"kubernetes.io/hostname"}]}}` | Pod affinity rules. |
| apiKey | string | `""` | Token to be used for authorizing access to the CAST AI API. |
| apiKeySecretRef | string | `""` | Name of secret with Token to be used for authorizing access to the API. apiKey and apiKeySecretRef are mutually exclusive. The referenced secret must provide the token in .data["API_KEY"]. |
| apiURL | string | `"api-grpc.cast.ai"` | URL to the CAST AI gRPC API server. |
| cache.analysisMemoMiB | int | `512` | Memory in MiB each proxy pod may use to remember how it analyzed each SQL statement, so repeated statements skip parsing. Also caps the largest statement it can remember. Raise it if the pod has spare memory and the workload sends many distinct or very large statements. |
| cache.defaultTTLSecs | int | `300` | Default TTL for cached results in seconds. |
| cache.maxMemoryMiB | string | `""` | Memory in MiB the responses cached on each proxy pod may take. Leave empty for no limit. Past 90% of it the least recently used are evicted, and a full cache stores nothing new. A pod uses well over this figure, so keep it to half of resources.memoryLimit or less; on PostgreSQL take cache.analysisMemoMiB off the limit first. |
| cloudSqlProxy.autoIamAuthn | bool | `false` | Have the proxy connect with Automatic IAM authentication. |
| cloudSqlProxy.basePort | int | `10000` | Starting number from which unique ports are sequentially assigned to each upstream Cloud SQL instance. |
| cloudSqlProxy.enabled | bool | `false` | Enable Cloud SQL Proxy sidecar for GCP Cloud SQL connections. |
| cloudSqlProxy.privateIp | bool | `false` | Have the proxy connect over private IP if connecting from a VPC-native GKE cluster. |
| cloudSqlProxy.resources.requests.cpu | string | `"1"` |  |
| cloudSqlProxy.resources.requests.memory | string | `"2Gi"` |  |
| cloudSqlProxyImage.pullPolicy | string | `"IfNotPresent"` |  |
| cloudSqlProxyImage.repository | string | `"gcr.io/cloud-sql-connectors/cloud-sql-proxy"` |  |
| cloudSqlProxyImage.tag | string | `""` | Overrides the image tag. Defaults to the chart's default Cloud SQL Proxy version. |
| cluster.connectionsPerPeer | string | `""` | Connections each pod opens to every peer. Leave empty to use one per worker thread (see serverThreads), which lets peer traffic grow with resources.cpu. Set explicitly only to override that. |
| cluster.enabled | bool | `true` | Enable distributed cache cluster mode. |
| cluster.refresh_interval_seconds | int | `10` | Refresh interval of DNS for peer discovery in seconds. |
| commonAnnotations | object | `{}` | Annotations to add to all resources. |
| commonLabels | object | `{}` | Labels to add to all resources. |
| connection_draining | object | `{"grace_period_seconds":55,"graceful_shutdown_timeout_seconds":5,"pre_stop_sleep_seconds":10}` | Connection draining configuration |
| connection_draining.grace_period_seconds | int | `55` | How long existing connections have to finish after SIGTERM. Must be > 0 |
| connection_draining.graceful_shutdown_timeout_seconds | int | `5` | How long the server waits for runtimes to shut down after the grace period. Must be > 0 |
| connection_draining.pre_stop_sleep_seconds | int | `10` | How long the pod's preStop hook sleeps before SIGTERM is delivered to the proxy (and to the pooler containers, when pooling is enabled). This gives the service endpoint propagation time to complete cluster-wide so no new traffic is routed to the pod while it drains existing connections. Pooler pods get this preStop time plus 65s (pgdog shutdown_timeout 60s + 5s margin) to terminate. Set to 0 to disable. |
| dnsConfig | object | `{}` | Pod DNS configuration. |
| dnsPolicy | string | `""` | Pod DNS policy. |
| endpoints | list | `[]` | Upstream database endpoints. Each entry needs `address` (host:port) and `readonly` (bool). |
| image.pullPolicy | string | `"IfNotPresent"` |  |
| image.repository | string | `""` | Overrides the image repository. Defaults to the image for `protocol`: `ghcr.io/castai/images/db-proxy-postgres` or `ghcr.io/castai/images/db-proxy-mysql`. |
| image.tag | string | `""` | Overrides the image tag. Defaults to the proxy version this chart pins. |
| keepalive | object | `{"count":3,"idle_seconds":60,"interval_seconds":10}` | TCP keepalive for client and database connections. Probing is the only way to tell a connection whose far end vanished *without closing* (an evicted pod, a lost node, a killed database instance etc.) from one that is merely idle. Without it the proxy would wait on a read that will never complete, holding the connection and the database session behind it until the pod restarts. |
| keepalive.count | int | `3` | Unanswered probes before the connection is dropped. |
| keepalive.idle_seconds | int | `60` | How long a connection may sit idle before the first probe. |
| keepalive.interval_seconds | int | `10` | Gap between probes once they start. |
| logLevel | string | `"info"` | Application log level. Supports "trace", "debug", "info", "warn", "error" |
| nodeSelector | object | `{}` | Pod node selector rules. |
| operationalMetricsFlushIntervalSeconds | int | `15` | Interval in seconds to flush operational metrics. Must be greater than 0. |
| organizationID | string | `""` | ID of the organization. |
| podAnnotations | object | `{}` | Extra annotations to add to the pod. |
| podLabels | object | `{}` | Extra labels to add to the pod. |
| pooling.affinity | object | `{"podAffinity":{"preferredDuringSchedulingIgnoredDuringExecution":[{"podAffinityTerm":{"labelSelector":{"matchExpressions":[{"key":"app.kubernetes.io/name","operator":"In","values":["APP_NAME"]},{"key":"app.kubernetes.io/component","operator":"In","values":["proxy"]}]},"topologyKey":"topology.kubernetes.io/zone"},"weight":100}]},"podAntiAffinity":{"requiredDuringSchedulingIgnoredDuringExecution":[{"labelSelector":{"matchExpressions":[{"key":"app.kubernetes.io/name","operator":"In","values":["APP_NAME"]},{"key":"app.kubernetes.io/component","operator":"In","values":["pooling"]}]},"topologyKey":"kubernetes.io/hostname"}]}}` | Affinity rules for the pooler pods. The default prefers co-locating pooler pods in the same availability zones as the proxy pods, so proxy-to-pooler traffic stays in-zone, and never schedules two pooler pods on the same node, so a single node failure cannot take down every pooler. The APP_NAME placeholder is replaced with the release name at render time. |
| pooling.configManager | object | `{"discovery":{"refresh_interval_seconds":10},"image":{"pullPolicy":"IfNotPresent","repository":"ghcr.io/castai/images/db-pooling","tag":""},"port":50051,"report_metrics_frequency_seconds":15,"resources":{"cpu":"10m","memoryLimit":"32Mi","memoryRequest":"32Mi"}}` | Configuration for the pooling configuration manager. |
| pooling.configManager.discovery | object | `{"refresh_interval_seconds":10}` | Peer discovery settings. |
| pooling.configManager.discovery.refresh_interval_seconds | int | `10` | Refresh interval of DNS for peer discovery in seconds. |
| pooling.configManager.port | int | `50051` | gRPC listen port for the config manager. |
| pooling.configManager.report_metrics_frequency_seconds | int | `15` | Frequency in which pooling metrics are reported in seconds. |
| pooling.databases | list | `["postgres"]` | Pre-configured database names. |
| pooling.directConnect | object | `{"enabled":false,"ports":{"readOnly":6144,"readWrite":6143}}` | Ports that bypass the pooler and route straight to configured endpoints. |
| pooling.directConnect.enabled | bool | `false` | Serve the direct ports alongside the pooled ones. |
| pooling.directConnect.ports.readOnly | int | `6144` | Port the proxy listens on for direct read-only connections. Only used when a read-only endpoint is configured. |
| pooling.directConnect.ports.readWrite | int | `6143` | Port the proxy listens on for direct read-write connections. |
| pooling.enabled | bool | `false` | Deploy the pooling config manager. |
| pooling.metricsPort | int | `9090` | Pooler metrics port. |
| pooling.pgdog | object | `{"admin":{"name":"pgdog_admin","password":"admin","user":"admin"},"config":{},"image":{"pullPolicy":"IfNotPresent","repository":"ghcr.io/castai/images/pgdogdev/pgdog","tag":""},"logLevel":"warn","port":5432,"resources":{"cpu":"1","memoryLimit":"1Gi","memoryRequest":"1Gi"}}` | Configure the PgDog section to deploy PgDog as the pooler. |
| pooling.pgdog.config | object | `{}` | PgDog [general] config overrides. Merged on top of template defaults (health checks, timeouts, passthrough_auth, log settings). Any key-value pair added here will be rendered into pgdog.toml. See https://docs.pgdog.dev/configuration/pgdog.toml/general/ |
| pooling.pgdog.logLevel | string | `"warn"` | Log level for PgDog. |
| pooling.pgdog.port | int | `5432` | Pooler listen port. Proxy connects to the pooler on this port. |
| pooling.podAnnotations | object | `{}` | Extra annotations to add to the pooler pods. |
| pooling.podLabels | object | `{}` | Extra labels to add to the pooler pods. |
| pooling.proxySql | object | `{"config":{"auto_increment_delay_multiplex":5,"connect_timeout_server":5000,"default_query_timeout":36000000,"free_connections_pct":5,"have_compress":true,"max_backend_connections":100,"max_connections":2048,"multiplexing":true,"stacksize":1048576,"threads":4},"image":{"pullPolicy":"IfNotPresent","repository":"ghcr.io/castai/images/proxysql/proxysql","tag":""},"ports":{"readOnly":6402,"readWrite":6401},"resources":{"cpu":"1","memoryLimit":"1Gi","memoryRequest":"1Gi"},"userSecretRef":"","usersSecretRef":""}` | Configure the ProxySQL section to deploy ProxySQL as the pooler (MySQL only). Mutually exclusive with pgdog. Requires protocol: "MySQL". |
| pooling.proxySql.ports.readOnly | int | `6402` | Listening port for read-only connections. |
| pooling.proxySql.ports.readWrite | int | `6401` | Listening port for read-write connections. |
| pooling.proxySql.userSecretRef | string | `""` | Deprecated: use `usersSecretRef`. Name of an existing Secret holding a single user's credentials in the DATABASE_USERNAME and DATABASE_PASSWORD data keys. May be combined with `usersSecretRef`. |
| pooling.proxySql.usersSecretRef | string | `""` | Name of an existing Secret listing the upstream DB users that clients may log in to ProxySQL as. ProxySQL authenticates client connections against these users and opens backend connections with the same credentials, so every application user connecting through the pooler must be listed. The Secret must have a `users.json` key holding a JSON array of `{"username": ..., "password": ...}` objects. Pooler pods read it at startup: run `kubectl rollout restart deployment/<release>-pooler` after changing it. Example:   cat > users.json <<'EOF'   [     {"username": "orders_app", "password": "<password>"},     {"username": "billing_app", "password": "<password>"}   ]   EOF   kubectl create secret generic db-proxy-users --from-file=users.json |
| pooling.replicas | int | `2` | Number of pooler replicas. |
| pooling.rollingUpdate | object | `{"maxSurge":1,"maxUnavailable":0}` | Rolling update strategy configuration for the pooler deployment. |
| pooling.rollingUpdate.maxSurge | int | `1` | Maximum number of pooler pods that can be created above the desired number during an update. |
| pooling.rollingUpdate.maxUnavailable | int | `0` | Maximum number of pooler pods that can be unavailable during an update. |
| pooling.service.trafficDistribution | string | `"PreferClose"` |  |
| pooling.topologySpreadConstraints | list | `[{"labelSelector":{"matchLabels":{"app.kubernetes.io/component":"pooling","app.kubernetes.io/name":"APP_NAME"}},"maxSkew":1,"topologyKey":"topology.kubernetes.io/zone","whenUnsatisfiable":"ScheduleAnyway"}]` | Pod topology spread constraints for the pooler pods. The APP_NAME placeholder is replaced with the release name at render time. |
| ports.cluster | int | `9050` | Cluster peer communication port. |
| ports.metrics | int | `9090` | Prometheus metrics port. |
| ports.readOnly | int | `6142` | Port the proxy listens on for read-only connections. Only used when a read-only upstream endpoint is configured: clients then connect through the `<release>-ro` service, which exposes the protocol's default port targeting this port. |
| ports.readWrite | int | `6141` | Port the proxy listens on for read-write connections. Clients connect through the release service, which exposes the protocol's default port (5432 PostgreSQL, 3306 MySQL) targeting this port. |
| priorityClass.create | bool | `true` | Whether the chart creates the PriorityClass. Set to false to reference a PriorityClass that already exists in the cluster. |
| priorityClass.name | string | `nil` | Name of the PriorityClass assigned to the proxy and pooler pods. If left unset, a name matching the release name is used to avoid collisions between releases in the same cluster. Set to "" to disable entirely: pods then keep the cluster default priority. |
| priorityClass.value | int | `1000000000` | Priority value of the created class (only used with create: true). 1,000,000,000 is the maximum user-definable value; higher values are reserved for kube-system. |
| protocol | string | `"PostgreSQL"` | Database protocol. |
| proxyID | string | `""` | ID of this proxy instance. |
| queryMetricsBufferSize | int | `50000` | Maximum query metrics queued before new ones are dropped |
| queryMetricsFlushIntervalSeconds | int | `5` | Interval in seconds to flush query metrics. Must be greater than 0. |
| queryMetricsMaxConcurrentRequests | int | `4` | Maximum query metric requests in flight at once. The dial for metric throughput |
| replicas | int | `2` |  |
| resources.cpu | string | `"2"` |  |
| resources.memoryLimit | string | `"2Gi"` |  |
| resources.memoryRequest | string | `"2Gi"` |  |
| rollingUpdate | object | `{"maxSurge":"100%","maxUnavailable":0}` | Rolling update strategy configuration. |
| rollingUpdate.maxSurge | string | `"100%"` | Maximum number of pods that can be created above the desired number of pods during an update. |
| rollingUpdate.maxUnavailable | int | `0` | Maximum number of pods that can be unavailable during an update. |
| serverThreads | string | `""` | Worker threads for each proxy listener that serves traffic. Leave empty to derive from resources.cpu, rounded up (minimum 1). Set explicitly only to override that. Cluster peer traffic gets as many threads at each end; other background services are fixed at one thread each and are unaffected. |
| service.trafficDistribution | string | `"PreferClose"` | Traffic distribution policy for the proxy services (read-write and read-only). Set to "PreferClose" to reduce inter-zone traffic. Requires Kubernetes 1.31+. |
| serviceAccountName | string | `""` | The name of the service account to be used by the pod. |
| tls.secretName | string | `""` | Name of a TLS secret (tls.crt/tls.key) to override the built-in self-signed cert. |
| tolerations | list | `[]` | Pod toleration rules. |
| topologySpreadConstraints | list | `[]` | Pod topology spread constraints. |

----------------------------------------------
Autogenerated from chart metadata using [helm-docs v1.11.0](https://github.com/norwoodj/helm-docs/releases/v1.11.0)
