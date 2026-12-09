{{/*
Expand the name of the chart.
*/}}
{{- define "omni-connect.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "omni-connect.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- include "omni-connect.resourceName" (dict "root" . "name" $name) }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Name of a resource owned by this release. The canonical releases omni-connect
and castai-omni-connect keep the plain names; any other release prefixes them.
*/}}
{{- define "omni-connect.resourceName" -}}
{{- if has .root.Release.Name (list "omni-connect" "castai-omni-connect") }}
{{- .name }}
{{- else }}
{{- printf "%s-%s" .root.Release.Name .name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}

{{- define "omni-connect.controlPlanePublicServiceName" -}}
{{- include "omni-connect.resourceName" (dict "root" . "name" "omni-controlplane-public") }}
{{- end }}

{{- define "omni-connect.controlPlanePrivateServiceName" -}}
{{- include "omni-connect.resourceName" (dict "root" . "name" "omni-controlplane-private") }}
{{- end }}

{{- define "omni-connect.controlPlaneClusterServiceName" -}}
{{- if .Values.controlPlane.service.public.enabled -}}
{{- include "omni-connect.controlPlanePublicServiceName" . -}}
{{- else -}}
{{- include "omni-connect.controlPlanePrivateServiceName" . -}}
{{- end -}}
{{- end }}

{{- define "omni-connect.controlPlaneAPIServiceName" -}}
{{- include "omni-connect.resourceName" (dict "root" . "name" "omni-controlplane-api") }}
{{- end }}

{{- define "omni-connect.controlPlaneDeploymentName" -}}
{{- include "omni-connect.resourceName" (dict "root" . "name" "omni-controlplane") }}
{{- end }}

{{- define "omni-connect.controlPlaneInternalTLSSecretName" -}}
{{- include "omni-connect.resourceName" (dict "root" . "name" "omni-controlplane-internal-tls") }}
{{- end }}

{{- define "omni-connect.controlPlaneInternalTLSCAConfigMapName" -}}
{{- include "omni-connect.resourceName" (dict "root" . "name" "omni-controlplane-internal-ca") }}
{{- end }}

{{- define "omni-connect.adminApiKeySecretName" -}}
{{- include "omni-connect.resourceName" (dict "root" . "name" "omni-admin-api-key") }}
{{- end }}

{{- define "omni-connect.localPathName" -}}
{{- include "omni-connect.resourceName" (dict "root" . "name" "omni-local-path") }}
{{- end }}

{{- define "omni-connect.nodeLocalDNSName" -}}
{{- include "omni-connect.resourceName" (dict "root" . "name" "omni-node-local-dns") }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "omni-connect.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "omni-connect.labels" -}}
{{ if gt (len .Values.commonLabels) 0 -}}
{{- with .Values.commonLabels }}
{{- toYaml . }}
{{- end }}
{{- end }}
helm.sh/chart: {{ include "omni-connect.chart" . }}
{{ include "omni-connect.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/component: omni-connect
{{- end }}

{{/*
Common Annotations
*/}}
{{- define "omni-connect.annotations" -}}
{{ if gt (len .Values.commonAnnotations) 0 -}}
{{- with .Values.commonAnnotations }}
{{- toYaml . }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "omni-connect.selectorLabels" -}}
app.kubernetes.io/name: {{ include "omni-connect.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "omni-connect.serviceAccountName" -}}
{{- if .Values.clusterAgent.serviceAccount.create }}
{{- default (include "omni-connect.fullname" .) .Values.clusterAgent.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.clusterAgent.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Postgres name and labels.
*/}}
{{- define "omni-connect.postgresName" -}}
omni-postgres
{{- end }}

{{- define "omni-connect.postgresLabels" -}}
{{ if gt (len .Values.commonLabels) 0 -}}
{{- with .Values.commonLabels }}
{{- toYaml . }}
{{- end }}
{{- end }}
helm.sh/chart: {{ include "omni-connect.chart" . }}
{{ include "omni-connect.postgresSelectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/component: postgres
{{- end }}

{{- define "omni-connect.postgresSelectorLabels" -}}
app.kubernetes.io/name: {{ include "omni-connect.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: postgres
{{- end }}
