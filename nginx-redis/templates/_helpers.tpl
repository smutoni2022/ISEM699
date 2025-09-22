{{- define "nginx-redis.name" -}}
{{- .Chart.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "nginx-redis.fullname" -}}
{{- printf "%s-%s" .Release.Name (include "nginx-redis.name" .) | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "nginx-redis.labels" -}}
app.kubernetes.io/name: {{ include "nginx-redis.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{- define "nginx-redis.selectorLabels" -}}
app.kubernetes.io/name: {{ include "nginx-redis.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}
