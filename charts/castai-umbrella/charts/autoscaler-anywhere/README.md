# autoscaler-anywhere

![Version: 0.5.0](https://img.shields.io/badge/Version-0.5.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square)

Wrapper chart for CAST AI Autoscaler Anywhere profile (non-managed clusters).

## Requirements

| Repository | Name | Version |
|------------|------|---------|
| https://castai.github.io/helm-charts | castai-agent | 0.168.1 |
| https://castai.github.io/helm-charts | castai-cluster-controller | 0.92.26 |
| https://castai.github.io/helm-charts | castai-evictor | 0.36.7 |
| https://castai.github.io/helm-charts | castai-pod-mutator | 0.17.16 |
| https://castai.github.io/helm-charts | castai-workload-autoscaler | 1.26.3 |
| https://castai.github.io/helm-charts | castai-workload-autoscaler-exporter | 1.26.2 |

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| castai-agent.apiKeySecretRef | string | `""` |  |
| castai-agent.createNamespace | bool | `false` |  |
| castai-agent.enabled | bool | `true` |  |
| castai-agent.metadataStore.createConfigMap | bool | `true` |  |
| castai-agent.provider | string | `"anywhere"` |  |
| castai-agent.replicaCount | int | `2` |  |
| castai-cluster-controller.autoscaling.enabled | bool | `true` |  |
| castai-cluster-controller.castai.apiKeySecretRef | string | `""` |  |
| castai-cluster-controller.enableTopologySpreadConstraints | bool | `true` |  |
| castai-cluster-controller.enabled | bool | `true` |  |
| castai-cluster-controller.envFrom[0].configMapRef.name | string | `"castai-agent-metadata"` |  |
| castai-evictor.aggressiveMode | bool | `false` |  |
| castai-evictor.enabled | bool | `true` |  |
| castai-evictor.envFrom[0].configMapRef.name | string | `"castai-agent-metadata"` |  |
| castai-evictor.evictorEnabled | bool | `false` | Top-level kill-switch for the evictor. Ships false: this profile never runs the evictor (replicaCount 0); the disabled EvictorConfig CR exists for the cluster-controller's EvictorConfig reconciliation. Set true to enable evictions. Explicit null or non-boolean values fail validation. |
| castai-evictor.overrideEnvFrom | bool | `false` |  |
| castai-evictor.replicaCount | int | `0` |  |
| castai-pod-mutator | object | `{"castai":{"apiKeySecretRef":"","configMapRef":"castai-agent-metadata"},"dependencyCheck":{"enabled":false},"enableTopologySpreadConstraints":true,"enabled":true,"envFrom":[{"configMapRef":{"name":"castai-agent-metadata"}}],"fullnameOverride":"castai-pod-mutator"}` | ------------------------------------------------------------------------- |
| castai-workload-autoscaler | object | `{"castai":{"apiKeySecretRef":"","configMapRef":"castai-agent-metadata"},"enabled":true,"fullnameOverride":"castai-workload-autoscaler"}` | ------------------------------------------------------------------------- |
| castai-workload-autoscaler-exporter.castai.apiKeySecretRef | string | `""` |  |
| castai-workload-autoscaler-exporter.castai.configMapRef | string | `"castai-agent-metadata"` |  |
| castai-workload-autoscaler-exporter.enabled | bool | `true` |  |
| castai-workload-autoscaler-exporter.fullnameOverride | string | `"castai-workload-autoscaler-exporter"` |  |

