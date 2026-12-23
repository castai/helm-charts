# autoscaler-openshift

![Version: 0.2.0](https://img.shields.io/badge/Version-0.2.0-informational?style=flat-square) ![Type: application](https://img.shields.io/badge/Type-application-informational?style=flat-square)

Wrapper chart for CAST AI Autoscaler OpenShift profile.

## Requirements

| Repository | Name | Version |
|------------|------|---------|
| https://castai.github.io/helm-charts | castai-agent | 0.168.1 |

## Values

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| castai-agent.apiKeySecretRef | string | `""` |  |
| castai-agent.containerSecurityContext.allowPrivilegeEscalation | bool | `false` |  |
| castai-agent.containerSecurityContext.capabilities.drop[0] | string | `"ALL"` |  |
| castai-agent.containerSecurityContext.readOnlyRootFilesystem | bool | `true` |  |
| castai-agent.createNamespace | bool | `false` |  |
| castai-agent.enabled | bool | `true` |  |
| castai-agent.image.repository | string | `"us-docker.pkg.dev/castai-hub/library/agent-rh-ubi"` |  |
| castai-agent.metadataStore.createConfigMap | bool | `true` |  |
| castai-agent.openshift.scc.enabled | bool | `true` |  |
| castai-agent.openshift.scc.useRestrictedProfile | bool | `true` |  |
| castai-agent.provider | string | `"openshift"` |  |
| castai-agent.replicaCount | int | `2` |  |
| castai-agent.securityContext.fsGroup | string | `nil` |  |
| castai-agent.securityContext.runAsGroup | string | `nil` |  |
| castai-agent.securityContext.runAsNonRoot | bool | `true` |  |
| castai-agent.securityContext.runAsUser | string | `nil` |  |
| castai-agent.securityContext.seccompProfile.type | string | `"RuntimeDefault"` |  |

