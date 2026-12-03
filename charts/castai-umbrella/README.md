# castai

Umbrella chart for CAST AI components.

## Requirements

| Repository | Name | Version |
|------------|------|---------|
| file://charts/autoscaler-anywhere | autoscaler-anywhere | * |
| file://charts/autoscaler-openshift | autoscaler-openshift | * |
| file://charts/autoscaler | autoscaler | * |
| file://charts/kent | kent | * |
| file://charts/readonly-profile | readonly-profile | * |

## Usage

This chart bundles three independent product profiles. Enable exactly one per install.

| Bundle | Enabled by | Target clusters | Components |
|--------|-----------|----------------|-----------|
| **autoscaler** | `tags.<mode>=true` | EKS, AKS, GKE (standard modes) | Mode-dependent — see [Autoscaler](#autoscaler) |
| **autoscaler-anywhere** | `tags.autoscaler-anywhere=true` | All other clusters (bare metal, on-prem, edge, GKE Autopilot, etc.) | castai-agent, castai-cluster-controller, castai-workload-autoscaler, castai-workload-autoscaler-exporter, castai-evictor, castai-pod-mutator |
| **kent** | `kent.enabled=true` | EKS only | castai-agent, castai-cluster-controller, castai-kentroller, castai-workload-autoscaler, castai-live, castai-pod-mutator |

> Not sure which bundle applies to your cluster? See the [Cast AI documentation](https://docs.cast.ai) for a full guide.

### Troubleshooting: `evictorEnabled is required`

Since chart version 0.48.0, the Evictor kill-switch `evictorEnabled` has no implicit default. An install that renders the Evictor must set the flag explicitly. Helm fails with this error when the flag is missing:

```text
autoscaler.castai-evictor.evictorEnabled is required (true or false) when the Evictor is enabled; it is no longer switched on or off by an implicit default (mode tag node-autoscaler)
```

The prefix and the mode tag vary: `autoscaler.castai-evictor...` for the `node-autoscaler`, `workload-autoscaler`, and `full` tags, and `autoscaler-anywhere.castai-evictor...` for the `autoscaler-anywhere` tag. When the Evictor is enabled without a mode tag, helm reports the same requirement as a schema error:

```text
- at '/castai-evictor': missing property 'evictorEnabled'
```

Decide the value before you add the flag. The install commands in this document do not include it, so the choice stays deliberate:

- `false`: the Evictor is installed but idle. No evictions and no node drains happen.
- `true`: the Evictor performs evictions and node drains according to its configuration.

Add exactly one line to your `helm upgrade --install` command:

```shell
# Autoscaler modes (node-autoscaler, workload-autoscaler, full):
--set autoscaler.castai-evictor.evictorEnabled=<false|true>

# Autoscaler Anywhere:
--set autoscaler-anywhere.castai-evictor.evictorEnabled=<false|true>
```

---

## Autoscaler

For standard EKS, AKS, and GKE clusters. Select exactly one mode tag — each tag enables a fixed set of components on top of the base observability stack.

### Modes

| Tag | Components | Purpose |
|-----|-----------|---------|
| `readonly` | castai-agent, castai-spot-handler, castai-kvisor, gpu-metrics-exporter | Observability only — no cluster changes |
| `node-autoscaler` | castai-agent, castai-spot-handler, castai-kvisor, gpu-metrics-exporter, castai-cluster-controller, castai-evictor, castai-pod-mutator, castai-pod-pinner, castai-live | Node provisioning and bin-packing |
| `workload-autoscaler` | castai-agent, castai-spot-handler, castai-kvisor, gpu-metrics-exporter, castai-cluster-controller, castai-evictor, castai-pod-mutator, castai-workload-autoscaler, castai-workload-autoscaler-exporter | Vertical pod autoscaling |
| `full` | castai-agent, castai-spot-handler, castai-kvisor, gpu-metrics-exporter, castai-cluster-controller, castai-evictor, castai-pod-mutator, castai-pod-pinner, castai-live, castai-workload-autoscaler, castai-workload-autoscaler-exporter | Node + workload autoscaling |

### Install

```shell
helm repo add castai-helm https://castai.github.io/helm-charts
helm repo update

helm upgrade --install castai castai-helm/castai \
  --namespace castai-agent --create-namespace \
  --set global.castai.apiKey=<YOUR_API_KEY> \
  --set global.castai.apiURL=https://api.cast.ai \
  --set global.castai.provider=<eks|aks|gke> \
  --set tags.readonly=true
```

Replace `tags.readonly` with the desired mode tag (`node-autoscaler`, `workload-autoscaler`, or `full`).

#### Using an external secret (Sealed Secrets / ESO / Vault)

If you manage secrets externally, pre-create a Secret and pass its name as `apiKeySecretRef` instead of `apiKey`:

```shell
kubectl create namespace castai-agent
kubectl create secret generic my-castai-credentials \
  --namespace castai-agent \
  --from-literal=API_KEY=<YOUR_API_KEY>

helm upgrade --install castai castai-helm/castai \
  --namespace castai-agent --create-namespace \
  --set global.castai.apiKeySecretRef=my-castai-credentials \
  --set global.castai.apiURL=https://api.cast.ai \
  --set global.castai.provider=<eks|aks|gke> \
  --set tags.readonly=true
```

The Secret must contain a key named `API_KEY` and be in the same namespace as the release. `apiKey` and `apiKeySecretRef` are mutually exclusive. The default value for `apiKeySecretRef` is `castai-credentials`, but any Secret name is accepted.

#### Using ExternalSecret (External Secrets Operator)

If you use the [External Secrets Operator](https://external-secrets.io), you can provision a credentials secret directly from your secret store using `extraObjects` — no manual `kubectl create secret` step required.

```yaml
global:
  castai:
    apiKey: ""                          # leave empty — ExternalSecret creates the secret
    apiKeySecretRef: castai-credentials # any name — must match target.name below
    apiURL: "https://api.cast.ai"
    provider: eks

tags:
  full: true

extraObjects:
  - apiVersion: external-secrets.io/v1beta1
    kind: ExternalSecret
    metadata:
      name: castai-api-key-sync
    spec:
      refreshInterval: 1h
      secretStoreRef:
        name: my-secret-store           # your SecretStore or ClusterSecretStore name
        kind: SecretStore
      target:
        name: castai-credentials        # must match global.castai.apiKeySecretRef
        creationPolicy: Owner
      data:
        - secretKey: API_KEY            # must be exactly this
          remoteRef:
            key: castai/api-key         # path in your secret store
```

The `ExternalSecret` is rendered into the same namespace as the release. All subcharts will find the secret named by `global.castai.apiKeySecretRef` automatically.

### Accepted mode upgrade paths

Upgrades add components; downgrades are not supported because removing active controllers can leave the cluster in an inconsistent state. If you need to move to a lower mode, uninstall the release first and re-install with the target mode.

| From \ To | `readonly` | `node-autoscaler` | `workload-autoscaler` | `full` |
|-----------|:----------:|:-----------------:|:---------------------:|:------:|
| `readonly` | — | ✓ | ✓ | ✓ |
| `node-autoscaler` | ✗ | — | ✗ | ✓ |
| `workload-autoscaler` | ✗ | ✗ | — | ✓ |
| `full` | ✗ | ✗ | ✗ | — |

### Upgrading between modes

Use `--reset-then-reuse-values` to preserve existing configuration when switching modes. Component overrides under `autoscaler.*` are stable across all mode upgrades.

```shell
helm upgrade castai castai-helm/castai \
  --namespace castai-agent \
  --reset-then-reuse-values \
  --set tags.readonly=false \
  --set tags.full=true
```

### Configuring individual components

Pass component-specific values through the `autoscaler.<component>.*` prefix:

```shell
helm upgrade --install castai castai-helm/castai \
  --namespace castai-agent --create-namespace \
  --set global.castai.apiKey=<YOUR_API_KEY> \
  --set global.castai.apiURL=https://api.cast.ai \
  --set global.castai.provider=eks \
  --set tags.full=true \
  --set autoscaler.castai-agent.replicaCount=2 \
  --set autoscaler.castai-evictor.resources.requests.memory=256Mi
```

Or via a values file:

```yaml
global:
  castai:
    apiKey: "<YOUR_API_KEY>"
    apiURL: "https://api.cast.ai"
    provider: eks

tags:
  full: true

autoscaler:
  castai-agent:
    replicaCount: 2
  castai-evictor:
    resources:
      requests:
        memory: 256Mi
```

```shell
helm upgrade --install castai castai-helm/castai \
  --namespace castai-agent --create-namespace \
  -f values.yaml
```

### Disabling a component

Any component can be excluded regardless of the selected mode:

```shell
helm upgrade castai castai-helm/castai \
  --namespace castai-agent \
  --reset-then-reuse-values \
  --set autoscaler.castai-kvisor.enabled=false
```

---

## Autoscaler Anywhere

For all other Kubernetes clusters (bare metal, on-prem, edge, GKE Autopilot, etc.). Authentication uses a pre-created credentials Secret instead of inline API key flags.

### Prerequisites

Create the credentials secret before installing (name must match `global.castai.apiKeySecretRef`, default: `castai-credentials`):

```shell
kubectl create namespace castai-agent
kubectl create secret generic castai-credentials \
  --namespace castai-agent \
  --from-literal=TOKEN=<YOUR_API_KEY>
```

### Install

```shell
helm upgrade --install castai castai-helm/castai \
  --namespace castai-agent --create-namespace \
  --set global.castai.apiURL=https://api.cast.ai \
  --set global.castai.apiKey=<YOUR_API_KEY> \
  --set tags.autoscaler-anywhere=true \
  --set autoscaler-anywhere.castai-agent.additionalEnv.ANYWHERE_CLUSTER_NAME=<CLUSTER_NAME>
```

The Evictor ships idle in this profile: `autoscaler-anywhere.castai-evictor.replicaCount` is `0` and `autoscaler-anywhere.castai-evictor.evictorEnabled` is `false`. No evictions and no node drains happen in this state. To enable evictions, flip both values in one upgrade:

```shell
helm upgrade castai castai-helm/castai \
  --namespace castai-agent \
  --reset-then-reuse-values \
  --set autoscaler-anywhere.castai-evictor.replicaCount=1 \
  --set autoscaler-anywhere.castai-evictor.evictorEnabled=true
```

If an install or upgrade fails with `evictorEnabled is required`, see [Troubleshooting](#troubleshooting-evictorenabled-is-required).

### Configuring individual components

Use the `autoscaler-anywhere.<component>.*` prefix:

```shell
helm upgrade castai castai-helm/castai \
  --namespace castai-agent \
  --reset-then-reuse-values \
  --set autoscaler-anywhere.castai-evictor.aggressiveMode=true
```

---

## Kent

CAST AI Kent profile for EKS clusters. Like Autoscaler Anywhere, authentication uses a pre-created credentials Secret.

### Prerequisites

Create the credentials secret before installing (name must match `global.castai.apiKeySecretRef`, default: `castai-credentials`):

```shell
kubectl create namespace castai-agent
kubectl create secret generic castai-credentials \
  --namespace castai-agent \
  --from-literal=TOKEN=<YOUR_API_KEY>
```

### Install

```shell
helm upgrade --install castai castai-helm/castai \
  --namespace castai-agent --create-namespace \
  --set global.castai.apiURL=https://api.cast.ai \
  --set global.castai.provider=<eks|aks> \
  --set kent.enabled=true
```

### Configuring individual components

Use the `kent.<component>.*` prefix:

```shell
helm upgrade castai castai-helm/castai \
  --namespace castai-agent \
  --reset-then-reuse-values \
  --set kent.metrics-server.enabled=true \
  --set kent.castai-live.controller.replicaCount=2
```

---

## Image registry

CAST AI images are migrating to GitHub Container Registry — charts now default to
`ghcr.io/castai/images/*`. The same images are also published to Google Artifact Registry
(`us-docker.pkg.dev/castai-hub/library/*`) with identical paths and tags, and both
registries are fully supported.

If your clusters cannot pull from `ghcr.io` (e.g. a registry allowlist) or you run into
any issue with the new registry, fall back to GAR with the ready-made values file
[`gar-values.yaml`](https://github.com/castai/helm-charts/blob/main/charts/castai-umbrella/gar-values.yaml):

```shell
helm upgrade --install castai castai-helm/castai \
  --namespace castai-agent --create-namespace \
  --set global.castai.apiKey=<YOUR_API_KEY> \
  --set global.castai.provider=<eks|aks|gke> \
  --set tags.full=true \
  -f gar-values.yaml
```

The file covers all profiles and only rewrites registry prefixes — image versions stay
managed by the chart, so it is safe to keep across chart upgrades.

---

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| autoscaler.castai-config-sync.enabled | bool | `false` |  |
| autoscaler.castai-storage-autoscaler.enabled | bool | `false` |  |
| extraObjects | list | `[]` | List of extra Kubernetes objects to render with the chart. Useful for deploying supporting resources such as ExternalSecrets alongside the umbrella. Each item must be a valid Kubernetes manifest (apiVersion, kind, metadata, spec). |
| global.castai.apiKey | string | `""` |  |
| global.castai.apiKeySecretRef | string | `"castai-credentials"` |  |
| global.castai.apiURL | string | `"https://api.cast.ai"` |  |
| global.castai.grpcURL | string | `"grpc.cast.ai:443"` |  |
| global.castai.provider | string | `""` |  |
| global.imagePullSecrets | list | `[]` |  |
| global.registry | string | `""` |  |
| global.tolerations | list | `[]` |  |
| kent.castai-storage-autoscaler.enabled | bool | `false` |  |
| kent.enabled | bool | `false` |  |
| kent.managedKarpenter | bool | `false` | Set true when the Karpenter controller is cloud-managed out-of-band (e.g. AKS NAP); the preflight hook will skip the in-cluster controller lookup instead of warning. |
| kent.preflight.enabled | bool | `true` |  |
| kent.preflight.image.digest | string | `"sha256:0b3b0999468fedb305078508c51b2aa3394314aea1d2d6758c12a56fb72d4973"` | KENT preflight kubectl image digest. |
| kent.preflight.image.repository | string | `"ghcr.io/castai/images/bitnami/kubectl"` | KENT preflight kubectl image repository. |
| tags | object | `{"autoscaler-anywhere":false,"autoscaler-openshift":false,"full":false,"node-autoscaler":false,"readonly":false,"workload-autoscaler":false}` | Profile mode selection (mutually exclusive — pick one). Component overrides are stable across all mode upgrades with --reuse-values:   --set autoscaler.castai-kvisor.enabled=false |

----------------------------------------------
Autogenerated from chart metadata using [helm-docs v1.11.0](https://github.com/norwoodj/helm-docs/releases/v1.11.0)
