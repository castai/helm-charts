# autoscaler

![Version: 0.3.0](https://img.shields.io/badge/Version-0.3.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square)

CAST AI autoscaler modes — readonly, node-autoscaler, workload-autoscaler, full.

## Requirements

| Repository | Name | Version |
|------------|------|---------|
| https://castai.github.io/helm-charts | castai-agent | 0.164.6 |
| https://castai.github.io/helm-charts | castai-cluster-controller | 0.92.25 |
| https://castai.github.io/helm-charts | castai-config-sync | 0.1.0-rc.1 |
| https://castai.github.io/helm-charts | castai-evictor | 0.35.161 |
| https://castai.github.io/helm-charts | castai-kvisor | 2.0.0 |
| https://castai.github.io/helm-charts | castai-live | 0.151.0 |
| https://castai.github.io/helm-charts | castai-pod-mutator | 0.17.14 |
| https://castai.github.io/helm-charts | castai-pod-pinner | 1.15.3 |
| https://castai.github.io/helm-charts | castai-spot-handler | 0.35.17 |
| https://castai.github.io/helm-charts | castai-storage-autoscaler | 0.6.0 |
| https://castai.github.io/helm-charts | castai-workload-autoscaler | 1.22.1 |
| https://castai.github.io/helm-charts | castai-workload-autoscaler-exporter | 1.22.1 |

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| castai-agent.apiKeySecretRef | string | `""` |  |
| castai-agent.createNamespace | bool | `false` |  |
| castai-agent.metadataStore.createConfigMap | bool | `true` |  |
| castai-agent.replicaCount | int | `2` |  |
| castai-cluster-controller.aks.enabled | bool | `false` |  |
| castai-cluster-controller.autoscaling.enabled | bool | `true` |  |
| castai-cluster-controller.castai.apiKeySecretRef | string | `""` |  |
| castai-cluster-controller.envFrom[0].configMapRef.name | string | `"castai-agent-metadata"` |  |
| castai-config-sync.apiURLConfigMap.key | string | `"API_URL"` |  |
| castai-config-sync.apiURLConfigMap.name | string | `"castai-agent-metadata"` |  |
| castai-config-sync.clusterIDConfigMap.key | string | `"CLUSTER_ID"` |  |
| castai-config-sync.clusterIDConfigMap.name | string | `"castai-agent-metadata"` |  |
| castai-config-sync.fullnameOverride | string | `"castai-config-sync"` |  |
| castai-evictor.aggressiveMode | bool | `false` |  |
| castai-evictor.envFrom[0].configMapRef.name | string | `"castai-agent-metadata"` |  |
| castai-evictor.evictorEnabled | string | `nil` | Top-level kill-switch for the evictor. Required whenever the evictor is enabled: explicitly (castai-evictor.enabled=true, enforced by this wrapper's values.schema.json) or through a mode tag (node-autoscaler/workload-autoscaler/full/autoscaler-anywhere, enforced by the umbrella root in templates/validate-values.yaml, where the root tags are visible). |
| castai-evictor.overrideEnvFrom | bool | `false` |  |
| castai-evictor.replicaCount | int | `1` |  |
| castai-kvisor.agent.gpu.enabled | bool | `true` |  |
| castai-kvisor.castai.apiKeySecretRef | string | `""` |  |
| castai-kvisor.castai.clusterIdConfigMapKeyRef.key | string | `"CLUSTER_ID"` |  |
| castai-kvisor.castai.clusterIdConfigMapKeyRef.name | string | `"castai-agent-metadata"` |  |
| castai-kvisor.fullnameOverride | string | `"castai-kvisor"` |  |
| castai-live.castai.apiKeySecretRef | string | `""` |  |
| castai-live.castai.configMapRef | string | `"castai-agent-metadata"` |  |
| castai-live.controller.replicaCount | int | `2` |  |
| castai-live.daemon.labelNodeSubnet | bool | `false` |  |
| castai-pod-mutator.castai.apiKeySecretRef | string | `""` |  |
| castai-pod-mutator.castai.configMapRef | string | `"castai-agent-metadata"` |  |
| castai-pod-mutator.dependencyCheck.enabled | bool | `false` |  |
| castai-pod-mutator.envFrom[0].configMapRef.name | string | `"castai-agent-metadata"` |  |
| castai-pod-mutator.fullnameOverride | string | `"castai-pod-mutator"` |  |
| castai-pod-pinner.castai.apiKeySecretRef | string | `""` |  |
| castai-pod-pinner.castai.clusterIdConfigMapKeyRef.key | string | `"CLUSTER_ID"` |  |
| castai-pod-pinner.castai.clusterIdConfigMapKeyRef.name | string | `"castai-agent-metadata"` |  |
| castai-pod-pinner.replicaCount | int | `0` |  |
| castai-spot-handler.apiKeySecretRef | string | `""` |  |
| castai-spot-handler.castai.clusterIdConfigMapKeyRef.key | string | `"CLUSTER_ID"` |  |
| castai-spot-handler.castai.clusterIdConfigMapKeyRef.name | string | `"castai-agent-metadata"` |  |
| castai-spot-handler.castai.provider | string | `""` |  |
| castai-storage-autoscaler.castai.apiKeySecretRef.key | string | `"API_KEY"` |  |
| castai-storage-autoscaler.castai.apiKeySecretRef.name | string | `"castai-credentials"` |  |
| castai-storage-autoscaler.castai.clusterIDConfigMapRef.key | string | `"CLUSTER_ID"` |  |
| castai-storage-autoscaler.castai.clusterIDConfigMapRef.name | string | `"castai-agent-metadata"` |  |
| castai-storage-autoscaler.castai.enabled | bool | `true` |  |
| castai-storage-autoscaler.castai.orgIDConfigMapRef.key | string | `"ORGANIZATION_ID"` |  |
| castai-storage-autoscaler.castai.orgIDConfigMapRef.name | string | `"castai-agent-metadata"` |  |
| castai-storage-autoscaler.fullnameOverride | string | `"castai-storage-autoscaler"` |  |
| castai-storage-autoscaler.serviceAccount.annotations | object | `{}` |  |
| castai-workload-autoscaler-exporter.castai.apiKeySecretRef | string | `""` |  |
| castai-workload-autoscaler-exporter.castai.configMapRef | string | `"castai-agent-metadata"` |  |
| castai-workload-autoscaler-exporter.fullnameOverride | string | `"castai-workload-autoscaler-exporter"` |  |
| castai-workload-autoscaler.castai.apiKeySecretRef | string | `""` |  |
| castai-workload-autoscaler.castai.configMapRef | string | `"castai-agent-metadata"` |  |
| castai-workload-autoscaler.fullnameOverride | string | `"castai-workload-autoscaler"` |  |

----------------------------------------------
Autogenerated from chart metadata using [helm-docs v1.11.0](https://github.com/norwoodj/helm-docs/releases/v1.11.0)
