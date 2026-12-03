#!/bin/bash
# Shared chart repository helper for ckad-008.
# Sourced by question setup scripts that need the local Helm repo.
# Provides: ckx_chart_repo_up  - builds charts and serves them at http://localhost:8879
#           ckx_purge_helm_repos - wipes ALL configured helm repositories
#                                  (candidate + root) so the candidate must
#                                  add every repo themselves
#
# Charts served (per exam design):
#   webchart 0.1.0 (default image.tag 1.25)
#   webchart 0.2.0 (default image.tag 1.26, adds podAnnotations + resources)
#   shop 1.0.0     (image.repository / image.tag driven)
# Values contract for webchart: replicaCount, image.repository, image.tag,
# service.type, service.port, env (map -> container env), message,
# podAnnotations (0.2.0), resources (0.2.0).

CKX_CHART_DIR=/opt/course/charts

ckx_purge_helm_repos() {
    for h in /root /home/candidate; do
        rm -f  "$h/.config/helm/repositories.yaml" 2> /dev/null
        rm -rf "$h/.cache/helm/repository"         2> /dev/null
    done
}

ckx_webchart_templates() {
    local dir="$1"
    mkdir -p "$dir/templates"
    cat <<'EOF' > "$dir/Chart.yaml"
apiVersion: v2
name: webchart
version: PLACEHOLDER_VERSION
EOF
    cat <<'EOF' > "$dir/values.yaml"
replicaCount: 1
image:
  repository: nginx
  tag: "PLACEHOLDER_TAG"
service:
  type: ClusterIP
  port: 80
env: {}
message: "hello"
EOF
    cat <<'EOF' > "$dir/templates/deployment.yaml"
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}-webchart
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      app: {{ .Release.Name }}-webchart
  template:
    metadata:
      labels:
        app: {{ .Release.Name }}-webchart
      {{- if .Values.podAnnotations }}
      annotations:
{{ toYaml .Values.podAnnotations | indent 8 }}
      {{- end }}
    spec:
      containers:
      - name: web
        image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
        ports:
        - containerPort: 80
        env:
        {{- range $k, $v := .Values.env }}
        - name: {{ $k }}
          value: {{ $v | quote }}
        {{- end }}
        {{- if .Values.resources }}
        resources:
{{ toYaml .Values.resources | indent 10 }}
        {{- end }}
EOF
    cat <<'EOF' > "$dir/templates/service.yaml"
apiVersion: v1
kind: Service
metadata:
  name: {{ .Release.Name }}-webchart
spec:
  type: {{ .Values.service.type }}
  selector:
    app: {{ .Release.Name }}-webchart
  ports:
  - port: {{ .Values.service.port }}
    targetPort: 80
EOF
    cat <<'EOF' > "$dir/templates/configmap.yaml"
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ .Release.Name }}-webchart-msg
data:
  message: {{ .Values.message | quote }}
EOF
}

ckx_shop_chart() {
    local dir="$1" ver="$2"
    mkdir -p "$dir/templates"
    cat <<EOF > "$dir/Chart.yaml"
apiVersion: v2
name: shop
version: $ver
EOF
    cat <<'EOF' > "$dir/values.yaml"
replicaCount: 2
image:
  repository: nginx
  tag: "1.25"
EOF
    cat <<'EOF' > "$dir/templates/deployment.yaml"
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}-shop
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      app: {{ .Release.Name }}-shop
  template:
    metadata:
      labels:
        app: {{ .Release.Name }}-shop
    spec:
      containers:
      - name: shop
        image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
        ports:
        - containerPort: 80
EOF
}

ckx_chart_repo_up() {
    mkdir -p "$CKX_CHART_DIR"

    if [ ! -f "$CKX_CHART_DIR/src/webchart-010/Chart.yaml" ]; then
        ckx_webchart_templates "$CKX_CHART_DIR/src/webchart-010"
        sed -i 's/PLACEHOLDER_VERSION/0.1.0/; s/PLACEHOLDER_TAG/1.25/' "$CKX_CHART_DIR/src/webchart-010/Chart.yaml" "$CKX_CHART_DIR/src/webchart-010/values.yaml"
    fi
    if [ ! -f "$CKX_CHART_DIR/src/webchart-020/Chart.yaml" ]; then
        ckx_webchart_templates "$CKX_CHART_DIR/src/webchart-020"
        sed -i 's/PLACEHOLDER_VERSION/0.2.0/; s/PLACEHOLDER_TAG/1.26/' "$CKX_CHART_DIR/src/webchart-020/Chart.yaml" "$CKX_CHART_DIR/src/webchart-020/values.yaml"
        printf 'podAnnotations: {}\nresources: {}\n' >> "$CKX_CHART_DIR/src/webchart-020/values.yaml"
    fi
    if [ ! -f "$CKX_CHART_DIR/src/shop-100/Chart.yaml" ]; then
        ckx_shop_chart "$CKX_CHART_DIR/src/shop-100" "1.0.0"
    fi

    helm package "$CKX_CHART_DIR/src/webchart-010" -d "$CKX_CHART_DIR" > /dev/null 2>&1
    helm package "$CKX_CHART_DIR/src/webchart-020" -d "$CKX_CHART_DIR" > /dev/null 2>&1
    helm package "$CKX_CHART_DIR/src/shop-100" -d "$CKX_CHART_DIR" > /dev/null 2>&1
    helm repo index "$CKX_CHART_DIR" --url http://localhost:8879 > /dev/null 2>&1

    if ! curl -s --max-time 3 http://localhost:8879/index.yaml > /dev/null 2>&1; then
        if command -v python3 > /dev/null 2>&1; then
            nohup python3 -m http.server 8879 --directory "$CKX_CHART_DIR" > /dev/null 2>&1 &
        else
            nohup busybox httpd -f -p 8879 -h "$CKX_CHART_DIR" > /dev/null 2>&1 &
        fi
        disown 2> /dev/null
        for i in $(seq 1 10); do
            curl -s --max-time 2 http://localhost:8879/index.yaml > /dev/null 2>&1 && break
            sleep 1
        done
    fi
    curl -s --max-time 3 http://localhost:8879/index.yaml | grep -q 'webchart' \
        || echo "Warning: chart repository at http://localhost:8879 is not serving webchart"
}
