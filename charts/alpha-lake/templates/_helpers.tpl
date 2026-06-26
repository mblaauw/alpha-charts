{{- define "alpha-lake.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "alpha-lake.fullname" -}}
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

{{- define "alpha-lake.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{- define "alpha-lake.labels" -}}
helm.sh/chart: {{ include "alpha-lake.chart" . }}
{{ include "alpha-lake.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "alpha-lake.selectorLabels" -}}
app.kubernetes.io/name: {{ include "alpha-lake.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "alpha-lake.serviceAccountName" -}}
{{- if .Values.serviceAccount.name }}
{{- .Values.serviceAccount.name }}
{{- else }}
{{- include "alpha-lake.fullname" . }}
{{- end }}
{{- end }}

{{- define "alpha-lake.postgresHost" -}}{{- if .Values.postgres.enabled }}{{ printf "%s-postgres" (include "alpha-lake.fullname" .) }}{{ else }}{{ .Values.external.postgres.host }}{{ end }}{{- end }}

{{- define "alpha-lake.postgresPort" -}}{{- if .Values.postgres.enabled }}{{ .Values.postgres.port }}{{ else }}{{ .Values.external.postgres.port }}{{ end }}{{- end }}

{{- define "alpha-lake.postgresDatabase" -}}{{- if .Values.postgres.enabled }}{{ .Values.postgres.database }}{{ else }}{{ .Values.external.postgres.database }}{{ end }}{{- end }}

{{- define "alpha-lake.postgresUser" -}}{{- if .Values.postgres.enabled }}{{ .Values.postgres.user }}{{ else }}{{ .Values.external.postgres.user }}{{ end }}{{- end }}

{{- define "alpha-lake.postgresPassword" -}}{{- if .Values.postgres.enabled }}{{ .Values.postgres.password }}{{ else }}{{ .Values.external.postgres.password }}{{ end }}{{- end }}

{{- define "alpha-lake.catalogUrl" -}}ducklake:postgres:dbname={{ include "alpha-lake.postgresDatabase" . }} host={{ include "alpha-lake.postgresHost" . }} port={{ include "alpha-lake.postgresPort" . }} user={{ include "alpha-lake.postgresUser" . }} password={{ include "alpha-lake.postgresPassword" . }}{{- end }}

{{- define "alpha-lake.s3Endpoint" -}}{{- if .Values.rustfs.enabled }}{{ printf "%s-rustfs:%v" (include "alpha-lake.fullname" .) .Values.rustfs.ports.s3 }}{{ else }}{{ .Values.external.s3.endpoint }}{{ end }}{{- end }}

{{- define "alpha-lake.s3AccessKey" -}}{{- if .Values.rustfs.enabled }}{{ .Values.rustfs.accessKey }}{{ else }}{{ .Values.external.s3.accessKey }}{{ end }}{{- end }}

{{- define "alpha-lake.s3SecretKey" -}}{{- if .Values.rustfs.enabled }}{{ .Values.rustfs.secretKey }}{{ else }}{{ .Values.external.s3.secretKey }}{{ end }}{{- end }}

{{- define "alpha-lake.s3UseSsl" -}}{{- if .Values.rustfs.enabled }}false{{ else }}{{ .Values.external.s3.useSsl | ternary "true" "false" }}{{ end }}{{- end }}
