{{/*
Resolve image repository: prepend global.registry if set.
*/}}
{{- define "workload-autoscaler.imageRepository" -}}
{{- $repository := required "image.repository must be provided" .Values.image.repository -}}
{{- $registry := ((.Values.global | default dict).registry) | default "" -}}
{{- if $registry -}}
{{- printf "%s/%s" (trimSuffix "/" $registry) $repository -}}
{{- else -}}
{{- $repository -}}
{{- end -}}
{{- end }}

{{/*
Expand the name of the chart.
*/}}
{{- define "workload-autoscaler.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "workload-autoscaler.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "workload-autoscaler.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "workload-autoscaler.labels" -}}
helm.sh/chart: {{ include "workload-autoscaler.chart" . }}
{{ include "workload-autoscaler.selectorLabels" . }}
{{- $appVersion := .Values.appVersion | default .Chart.AppVersion }}
{{- if $appVersion }}
app.kubernetes.io/version: {{ $appVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Test labels
*/}}
{{- define "workload-autoscaler.testLabels" -}}
{{- $labels := include "workload-autoscaler.labels" . | fromYaml -}}
{{- /* Override name so test pods are excluded from topologySpreadConstraints/affinity selectors */ -}}
{{- $labels = merge (dict "app.kubernetes.io/name" "castai-workload-autoscaler-test") $labels -}}
{{- toYaml $labels -}}
{{- end }}

{{/*
Healthcheck labels
*/}}
{{- define "workload-autoscaler.healthcheckLabels" -}}
{{- $labels := include "workload-autoscaler.labels" . | fromYaml -}}
{{- $labels = merge (dict "app.kubernetes.io/name" "castai-workload-autoscaler-healthcheck" "autoscaling.cast.ai/healthcheck" "true" "workload-autoscaler.cast.ai/enabled" "true") $labels -}}
{{- toYaml $labels -}}
{{- end }}

{{- define "workload-autoscaler.healthcheckRunnerLabels" -}}
{{- $labels := include "workload-autoscaler.labels" . | fromYaml -}}
{{- $labels = merge (dict "app.kubernetes.io/name" "castai-workload-autoscaler-healthcheck-runner" "workload-autoscaler.cast.ai/ignore" "true") $labels -}}
{{- toYaml $labels -}}
{{- end }}

{{- define "workload-autoscaler.preDeleteHookLabels" -}}
{{- $labels := include "workload-autoscaler.labels" . | fromYaml -}}
{{- $labels = merge (dict "app.kubernetes.io/name" "castai-workload-autoscaler-pre-delete-hook" "workload-autoscaler.cast.ai/ignore" "true") $labels -}}
{{- toYaml $labels -}}
{{- end }}

{{/*
Annotations that exclude the object from ArgoCD tracking, diff, and health assessment.
*/}}
{{- define "workload-autoscaler.argoCDTrackingExcludedAnnotations" -}}
argocd.argoproj.io/sync-options: Prune=false
argocd.argoproj.io/compare-options: IgnoreExtraneous
argocd.argoproj.io/ignore-healthcheck: "true"
{{- end }}

{{/*
Selector labels
*/}}
{{- define "workload-autoscaler.selectorLabels" -}}
app.kubernetes.io/name: {{ include "workload-autoscaler.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Common Annotations
*/}}
{{- define "workload-autoscaler.annotations" -}}
{{ if gt (len .Values.commonAnnotations) 0 -}}
{{- with .Values.commonAnnotations }}
{{- toYaml . }}
{{- end }}
{{- end }}
{{- end }}

{{- define "workload-autoscaler.webhookName" -}}
{{ include "workload-autoscaler.fullname" . }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "workload-autoscaler.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "workload-autoscaler.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{- define "workload-autoscaler.exludeSelfLabelSelectors" -}}
{{- /* Only exclude by name, not instance, to work with umbrella charts where multiple
       workloads share the same .Release.Name (instance label). Using instance would
       incorrectly exclude other workloads like kentroller from webhook mutation. */ -}}
{{- range splitList "\n" (include "workload-autoscaler.selectorLabels" .)  }}
  {{- /* we split label keypair by `:`. Let's hope there are no `:` in the key*/ -}}
  {{- $parts := splitn ":" 2 . -}}
  {{- $key := trim $parts._0 -}}
  {{- $value := trim $parts._1 }}
  {{- /* Skip instance label to avoid excluding other workloads in umbrella charts */ -}}
  {{- if ne $key "app.kubernetes.io/instance" }}
- key: {{ $key | quote }}
  operator: NotIn
  values:
    - {{ $value | quote }}
  {{- end }}
{{- end }}
{{- end }}

{{- define "workload-autoscaler.leaderElectionLeaseName" -}}
{{- if and .Values.leaderElection .Values.leaderElection.leaseName }}
{{- quote .Values.leaderElection.leaseName }}
{{- else }}
{{- quote "castai-workload-autoscaler" -}}
{{- end }}
{{- end }}

{{- define "workload-autoscaler.certsSecretName" -}}
{{ include "workload-autoscaler.fullname" . }}-certs
{{- end }}

{{/*
Detect if running on GKE Autopilot
Checks for Autopilot-specific resources in the cluster
*/}}
{{- define "workload-autoscaler.isAutopilot" -}}
{{- if .Values.autopilot.enabled -}}
true
{{- else if .Values.autopilot.autoDetect -}}
  {{- /* Check for Warden validating webhook (Autopilot-specific) */ -}}
  {{- $wardenWebhook := lookup "admissionregistration.k8s.io/v1" "ValidatingWebhookConfiguration" "" "warden-validating.config.common-webhooks.networking.gke.io" -}}
  {{- if $wardenWebhook -}}
true
  {{- end -}}
{{- end -}}
{{- end -}}

{{/*
Enforce minimum CPU value for Autopilot when podAntiAffinity is in use.
Takes a CPU value string and returns it unchanged or 500m minimum if on Autopilot
Usage: include "workload-autoscaler.enforceCPUMinimum" (dict "cpu" .Values.resources.requests.cpu "context" .)
*/}}
{{- define "workload-autoscaler.enforceCPUMinimum" -}}
{{- $isAutopilot := eq (include "workload-autoscaler.isAutopilot" .context) "true" -}}
{{- $hasPodAntiAffinity := and .context.Values.affinity (hasKey .context.Values.affinity "podAntiAffinity") -}}
{{- $cpuValue := .cpu | toString -}}
{{- if and $isAutopilot $hasPodAntiAffinity -}}
  {{- /* On Autopilot, enforce minimum 500m CPU */ -}}
  {{- $cpuMillicores := 0 -}}
  {{- if hasSuffix "m" $cpuValue -}}
    {{- $cpuMillicores = trimSuffix "m" $cpuValue | int -}}
  {{- else -}}
    {{- /* Convert cores to millicores (e.g., "1" -> 1000, "0.5" -> 500) */ -}}
    {{- $cpuMillicores = mulf ($cpuValue | float64) 1000.0 | int -}}
  {{- end -}}
  {{- if lt $cpuMillicores 500 -}}
500m
  {{- else if hasSuffix "m" $cpuValue -}}
{{ $cpuValue }}
  {{- else -}}
{{ printf "%dm" $cpuMillicores }}
  {{- end -}}
{{- else -}}
{{ $cpuValue }}
{{- end -}}
{{- end -}}

{{/*
Get CPU request based on Autopilot detection
Autopilot requires minimum 500m CPU when using pod anti-affinity
*/}}
{{- define "workload-autoscaler.resources.requests.cpu" -}}
{{- if not .Values.resources.requests.cpu -}}
  {{- fail "resources.requests.cpu is required but not set" -}}
{{- end -}}
{{- include "workload-autoscaler.enforceCPUMinimum" (dict "cpu" .Values.resources.requests.cpu "context" .) -}}
{{- end -}}

{{/*
Get CPU limit based on Autopilot detection
Autopilot requires minimum 500m CPU when using pod anti-affinity
*/}}
{{- define "workload-autoscaler.resources.limits.cpu" -}}
{{- if not .Values.resources.limits.cpu -}}
  {{- /* No CPU limit set, return empty */ -}}
{{- else -}}
{{- include "workload-autoscaler.enforceCPUMinimum" (dict "cpu" .Values.resources.limits.cpu "context" .) -}}
{{- end -}}
{{- end -}}

{{/*
Resolve imagePullSecrets: merge global.imagePullSecrets with local imagePullSecrets.
*/}}
{{- define "workload-autoscaler.imagePullSecrets" -}}
{{- $global := .Values.global | default dict -}}
{{- $combined := concat ($global.imagePullSecrets | default list) (.Values.imagePullSecrets | default list) -}}
{{- if $combined -}}
{{ toYaml $combined }}
{{- end -}}
{{- end }}

{{/*
Resolve JMX exporter imagePullSecrets: merge global.imagePullSecrets with jmxExporter.imagePullSecrets.
Returns a comma-separated list of secret names for the JMX_EXPORTER_IMAGE_PULL_SECRETS env var.
*/}}
{{- define "workload-autoscaler.jmxExporter.imagePullSecretNames" -}}
{{- $global := .Values.global | default dict -}}
{{- $combined := concat ($global.imagePullSecrets | default list) (.Values.jmxExporter.imagePullSecrets | default list) -}}
{{- range $i, $s := $combined }}{{ if $i }},{{ end }}{{ $s.name }}{{- end -}}
{{- end }}

{{/*
Merge global and chart-level tolerations.
*/}}
{{- define "workload-autoscaler.tolerations" -}}
{{- $global := .Values.global | default dict -}}
{{- with concat ($global.tolerations | default list) (.Values.tolerations | default list) -}}
{{ toYaml . }}
{{- end -}}
{{- end }}

{{/*
Build comma-separated --flag=value args from clusterAutoscaler.args map.
Keys are used as-is (same format as cluster-autoscaler CLI flags).
*/}}
{{- define "workload-autoscaler.clusterAutoscalerArgs" -}}
{{- $args := list -}}
{{- range $key, $value := .Values.clusterAutoscaler.args -}}
  {{- $args = append $args (printf "--%s=%s" $key (toString $value)) -}}
{{- end -}}
{{- join "," $args -}}
{{- end -}}

{{/*
Determine whether the "admissions.enforcer/disabled" annotation should be added
to the MutatingWebhookConfiguration.

When webhook.aksAdmissionsEnforcerDisabled is:
  - "auto" (default): add when the provider resolves to "aks", or when it cannot
    be resolved at all (fail open — the annotation is ignored on non-AKS clusters)
  - "true": always add
  - "false": never add

The provider resolves like the castai-agent chart: chart-local .Values.provider
first, falling back to .Values.global.castai.provider. Standalone installs may
have neither (e.g. historical releases deployed without globals) — fail open
there: on AKS the admissions enforcer would block our webhook from protected
namespaces, while non-AKS clusters simply ignore the annotation.

Source: https://learn.microsoft.com/en-us/azure/aks/faq#can-admission-controller-webhooks-affect-kube-system-and-internal-aks-namespaces-
*/}}
{{- define "workload-autoscaler.aksAdmissionsEnforcerDisabled" -}}
{{- $setting := "auto" -}}
{{- if hasKey .Values.webhook "aksAdmissionsEnforcerDisabled" -}}
{{- $setting = toString .Values.webhook.aksAdmissionsEnforcerDisabled -}}
{{- end -}}
{{- $global := .Values.global | default dict -}}
{{- $provider := .Values.provider | default (dig "castai" "provider" "" $global) -}}
{{- if eq $setting "true" -}}
true
{{- else if and (eq $setting "auto") (or (eq $provider "") (eq $provider "aks")) -}}
true
{{- end -}}
{{- end -}}
