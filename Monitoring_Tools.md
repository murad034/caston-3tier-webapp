# Phase 5: Monitoring Tools - Complete Guide

## 📊 Overview

This document provides comprehensive guidance for deploying and configuring monitoring tools (Prometheus, Loki, Grafana) for the BMI Health Tracker application in Kubernetes.

## 🎯 Monitoring Architecture

```mermaid
graph TB
    subgraph "Application Pods"
        FE[Frontend Pods]
        BE[Backend Pods]
        DB[PostgreSQL Pod]
    end
    
    subgraph "Monitoring Stack"
        PROM[Prometheus]
        LOKI[Loki]
        PROMTAIL[Promtail DaemonSet]
        GRAFANA[Grafana]
    end
    
    subgraph "Dashboards"
        APP_DASH[Application Dashboard]
        K8S_DASH[Kubernetes Dashboard]
    end
    
    FE -->|Metrics| PROM
    BE -->|Metrics| PROM
    DB -->|Metrics| PROM
    
    FE -->|Logs| PROMTAIL
    BE -->|Logs| PROMTAIL
    DB -->|Logs| PROMTAIL
    
    PROMTAIL -->|Push Logs| LOKI
    
    PROM -->|Data Source| GRAFANA
    LOKI -->|Data Source| GRAFANA
    
    GRAFANA -->|Visualize| APP_DASH
    GRAFANA -->|Visualize| K8S_DASH
```

## 📁 File Structure

```
monitoring/
├── namespace.yaml                  # Monitoring namespace
├── prometheus-config.yaml          # Prometheus configuration
├── prometheus-rbac.yaml           # Prometheus RBAC
├── prometheus-deployment.yaml     # Prometheus deployment
├── loki-config.yaml              # Loki configuration
├── loki-deployment.yaml          # Loki deployment
├── promtail-config.yaml          # Promtail log collector config
├── promtail-daemonset.yaml       # Promtail DaemonSet
├── grafana-datasources.yaml      # Grafana data sources
└── grafana-deployment.yaml       # Grafana deployment

grafana/dashboards/
├── application-dashboard.json     # Application metrics dashboard
└── kubernetes-dashboard.json      # Kubernetes cluster dashboard
```

## 🚀 Deployment Steps

### 1. Prerequisites

Ensure you have:
- ✅ Kubernetes cluster running (Minikube or Docker Desktop)
- ✅ `kubectl` configured
- ✅ Application deployed (Phase 3)
- ✅ Secrets configured (Phase 4)

### 2. Deploy Monitoring Namespace

```bash
kubectl apply -f monitoring/namespace.yaml
```

**Verify:**
```bash
kubectl get namespace monitoring
```

### 3. Deploy Prometheus

Prometheus scrapes metrics from Kubernetes API, nodes, pods, and your application.

```bash
# Apply RBAC for Prometheus
kubectl apply -f monitoring/prometheus-rbac.yaml

# Apply Prometheus configuration
kubectl apply -f monitoring/prometheus-config.yaml

# Deploy Prometheus
kubectl apply -f monitoring/prometheus-deployment.yaml
```

**Verify Prometheus:**
```bash
# Check deployment
kubectl get pods -n monitoring -l app=prometheus

# Check service
kubectl get svc -n monitoring prometheus

# Port-forward to access UI
kubectl port-forward -n monitoring svc/prometheus 9090:9090
```

Access Prometheus at: http://localhost:9090

**Test Queries:**
- `up` - Check all targets
- `kube_pod_status_phase` - Pod statuses
- `rate(http_requests_total[5m])` - HTTP request rate

### 4. Deploy Loki (Log Aggregation)

Loki collects and stores logs from all application pods.

```bash
# Apply Loki configuration
kubectl apply -f monitoring/loki-config.yaml

# Deploy Loki
kubectl apply -f monitoring/loki-deployment.yaml
```

**Verify Loki:**
```bash
# Check deployment
kubectl get pods -n monitoring -l app=loki

# Check service
kubectl get svc -n monitoring loki

# Port-forward to access API
kubectl port-forward -n monitoring svc/loki 3100:3100
```

Test Loki: http://localhost:3100/ready

### 5. Deploy Promtail (Log Collector)

Promtail runs as a DaemonSet on each node, collecting container logs and shipping to Loki.

```bash
# Apply Promtail configuration
kubectl apply -f monitoring/promtail-config.yaml

# Deploy Promtail DaemonSet
kubectl apply -f monitoring/promtail-daemonset.yaml
```

**Verify Promtail:**
```bash
# Check DaemonSet (should have 1 pod per node)
kubectl get daemonset -n monitoring promtail

# Check pods
kubectl get pods -n monitoring -l app=promtail

# Check logs
kubectl logs -n monitoring -l app=promtail --tail=50
```

### 6. Deploy Grafana

Grafana provides visualization dashboards for metrics and logs.

```bash
# Apply Grafana data sources
kubectl apply -f monitoring/grafana-datasources.yaml

# Deploy Grafana
kubectl apply -f monitoring/grafana-deployment.yaml
```

**Verify Grafana:**
```bash
# Check deployment
kubectl get pods -n monitoring -l app=grafana

# Check service
kubectl get svc -n monitoring grafana
```

**Access Grafana:**

**Option 1: NodePort (Minikube/Docker Desktop)**
```bash
# Get Minikube IP (if using Minikube)
minikube ip

# Access at: http://<minikube-ip>:30000
# Or with Docker Desktop: http://localhost:30000
```

**Option 2: Port Forward**
```bash
kubectl port-forward -n monitoring svc/grafana 3000:3000
```
Access at: http://localhost:3000

**Login Credentials:**
- Username: `admin`
- Password: `admin` (change after first login!)

### 7. Import Dashboards

**Method 1: Manual Import (Recommended)**

1. Login to Grafana (http://localhost:3000)
2. Click **+** (Create) → **Import**
3. Click **Upload JSON file**
4. Select `grafana/dashboards/application-dashboard.json`
5. Click **Import**
6. Repeat for `kubernetes-dashboard.json`

**Method 2: ConfigMap (Automated)**

```bash
# Create ConfigMap with dashboards
kubectl create configmap grafana-dashboards \
  --from-file=grafana/dashboards/ \
  -n monitoring

# Update grafana-deployment.yaml to mount dashboards
# (Add volume mount for /etc/grafana/provisioning/dashboards)
```

## 📊 Dashboard Overview

### 1. Application Dashboard

**URL:** http://localhost:3000/d/bmi-health-app

**Panels:**
- **HTTP Request Rate** - Requests per second by service
- **Response Time (p95)** - 95th percentile latency
- **CPU Usage by Pod** - CPU utilization per pod
- **Memory Usage by Pod** - Memory consumption per pod
- **Error Rate** - 4xx and 5xx error rates
- **Pod Status** - Health status of all pods

**Metrics:**
- `http_requests_total` - Total HTTP requests
- `http_request_duration_seconds` - Request latency histogram
- `container_cpu_usage_seconds_total` - CPU usage
- `container_memory_working_set_bytes` - Memory usage
- `kube_pod_status_ready` - Pod readiness

### 2. Kubernetes Cluster Dashboard

**URL:** http://localhost:3000/d/kubernetes-cluster

**Panels:**
- **Total Nodes** - Number of cluster nodes
- **Running Pods** - Total running pods
- **Total Deployments** - Number of deployments
- **Total Services** - Number of services
- **Node CPU Usage** - CPU usage per node
- **Node Memory Usage** - Memory usage per node
- **Network I/O** - Network traffic by device
- **Disk Usage** - Filesystem usage
- **Pods by Namespace** - Pod distribution

## 🔍 Using the Monitoring Stack

### Querying Metrics (Prometheus)

**Common Queries:**

```promql
# Pod CPU usage percentage
sum(rate(container_cpu_usage_seconds_total{namespace="bmi-health-app"}[5m])) by (pod) * 100

# Pod memory usage in MB
sum(container_memory_working_set_bytes{namespace="bmi-health-app"}) by (pod) / 1024 / 1024

# HTTP request rate
sum(rate(http_requests_total{namespace="bmi-health-app"}[5m])) by (app)

# Error rate
sum(rate(http_requests_total{namespace="bmi-health-app",status=~"5.."}[5m]))

# Request latency p95
histogram_quantile(0.95, sum(rate(http_request_duration_seconds_bucket[5m])) by (le, app))

# Pod restart count
sum(kube_pod_container_status_restarts_total{namespace="bmi-health-app"}) by (pod)
```

### Querying Logs (Loki)

**LogQL Examples:**

```logql
# All logs from bmi-health-app namespace
{namespace="bmi-health-app"}

# Backend logs only
{namespace="bmi-health-app", app="backend"}

# Logs containing errors
{namespace="bmi-health-app"} |= "error"

# Logs with JSON parsing
{namespace="bmi-health-app"} | json | level="error"

# Rate of error logs
rate({namespace="bmi-health-app"} |= "error" [5m])

# Frontend logs from last hour
{namespace="bmi-health-app", app="frontend"} [1h]
```

## 🔧 Configuration Details

### Prometheus Configuration

**Scrape Intervals:**
- Global: 15 seconds
- Evaluation: 15 seconds
- Retention: 15 days

**Scrape Jobs:**
1. **prometheus** - Self-monitoring
2. **kubernetes-apiservers** - Kubernetes API server metrics
3. **kubernetes-nodes** - Node metrics
4. **kubernetes-pods** - Auto-discover pods with `prometheus.io/scrape: "true"`
5. **backend** - Backend application pods
6. **frontend** - Frontend application pods
7. **postgresql** - Database metrics (requires postgres_exporter)

**Add Metrics to Your App:**

**Backend (Node.js):**
```javascript
const promClient = require('prom-client');

// Enable default metrics
promClient.collectDefaultMetrics();

// Custom metrics
const httpRequestDuration = new promClient.Histogram({
  name: 'http_request_duration_seconds',
  help: 'Duration of HTTP requests in seconds',
  labelNames: ['method', 'route', 'status']
});

// Expose /metrics endpoint
app.get('/metrics', async (req, res) => {
  res.set('Content-Type', promClient.register.contentType);
  res.end(await promClient.register.metrics());
});
```

**Add Annotations to Deployment:**
```yaml
spec:
  template:
    metadata:
      annotations:
        prometheus.io/scrape: "true"
        prometheus.io/port: "3001"
        prometheus.io/path: "/metrics"
```

### Loki Configuration

**Storage:**
- Type: Filesystem (local storage)
- Chunks: `/loki/chunks`
- Rules: `/loki/rules`
- Retention: Configurable (default: unlimited)

**Limits:**
- Ingestion rate: 10 MB/s
- Ingestion burst: 20 MB
- Reject old samples: 168 hours (7 days)

**For Production:**
```yaml
# Use object storage (S3, GCS, Azure Blob)
storage:
  s3:
    endpoint: s3.amazonaws.com
    bucketnames: my-loki-bucket
    access_key_id: ${AWS_ACCESS_KEY_ID}
    secret_access_key: ${AWS_SECRET_ACCESS_KEY}
```

### Grafana Configuration

**Data Sources:**
1. **Prometheus** - http://prometheus:9090 (default)
2. **Loki** - http://loki:3100

**Environment Variables:**
- `GF_SECURITY_ADMIN_USER` - Admin username (default: admin)
- `GF_SECURITY_ADMIN_PASSWORD` - Admin password (default: admin)
- `GF_USERS_ALLOW_SIGN_UP` - Allow user registration (false)
- `GF_SERVER_ROOT_URL` - External URL

**Change Admin Password:**
```bash
# Method 1: Environment variable (recommended)
kubectl set env deployment/grafana -n monitoring \
  GF_SECURITY_ADMIN_PASSWORD=YourSecurePassword123

# Method 2: Grafana UI
# Login → Profile → Change Password
```

## 📈 Production Recommendations

### 1. Persistent Storage

**Prometheus:**
```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: prometheus-pvc
  namespace: monitoring
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 50Gi
```

**Loki:**
```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: loki-pvc
  namespace: monitoring
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 100Gi
```

**Update Deployments:**
```yaml
volumes:
- name: prometheus-storage
  persistentVolumeClaim:
    claimName: prometheus-pvc
```

### 2. High Availability

**Prometheus:**
- Run 2+ replicas with `--web.enable-lifecycle`
- Use Thanos for long-term storage and global queries
- Configure service discovery for dynamic targets

**Loki:**
- Deploy in microservices mode (distributor, ingester, querier)
- Use object storage (S3, GCS, Azure Blob)
- Configure replication factor ≥ 2

**Grafana:**
- Use MySQL/PostgreSQL backend for HA
- Configure session storage (Redis)
- Deploy 2+ replicas with shared database

### 3. Security

**Authentication:**
```yaml
# Grafana OAuth/LDAP
env:
- name: GF_AUTH_GENERIC_OAUTH_ENABLED
  value: "true"
- name: GF_AUTH_GENERIC_OAUTH_CLIENT_ID
  valueFrom:
    secretKeyRef:
      name: grafana-oauth
      key: client-id
```

**TLS/HTTPS:**
```yaml
# Ingress for Grafana
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: grafana-ingress
  namespace: monitoring
  annotations:
    cert-manager.io/cluster-issuer: letsencrypt-prod
spec:
  tls:
  - hosts:
    - grafana.example.com
    secretName: grafana-tls
  rules:
  - host: grafana.example.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: grafana
            port:
              number: 3000
```

**Network Policies:**
```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: monitoring-netpol
  namespace: monitoring
spec:
  podSelector: {}
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          name: bmi-health-app
    - namespaceSelector:
        matchLabels:
          name: monitoring
```

### 4. Resource Sizing

**Development/Testing:**
- Prometheus: 500m CPU, 512Mi RAM
- Loki: 250m CPU, 512Mi RAM
- Grafana: 250m CPU, 256Mi RAM
- Promtail: 100m CPU, 128Mi RAM

**Production (per replica):**
- Prometheus: 2 CPU, 4Gi RAM
- Loki: 1 CPU, 2Gi RAM
- Grafana: 500m CPU, 1Gi RAM
- Promtail: 200m CPU, 256Mi RAM

### 5. Alerting

**Create Alertmanager:**
```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: alertmanager-config
  namespace: monitoring
data:
  alertmanager.yml: |
    global:
      resolve_timeout: 5m
    route:
      receiver: 'team-email'
      group_by: ['alertname', 'cluster', 'service']
      group_wait: 10s
      group_interval: 10s
      repeat_interval: 12h
    receivers:
    - name: 'team-email'
      email_configs:
      - to: 'devops@example.com'
        from: 'alertmanager@example.com'
        smarthost: 'smtp.gmail.com:587'
        auth_username: 'alerts@example.com'
        auth_password: 'app-password'
```

**Define Alert Rules:**
```yaml
# prometheus-rules.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: prometheus-rules
  namespace: monitoring
data:
  alerts.yml: |
    groups:
    - name: application
      interval: 30s
      rules:
      - alert: HighErrorRate
        expr: rate(http_requests_total{status=~"5.."}[5m]) > 0.05
        for: 5m
        labels:
          severity: critical
        annotations:
          summary: "High error rate detected"
          description: "Error rate is {{ $value }} errors/sec"
      
      - alert: PodDown
        expr: kube_pod_status_phase{namespace="bmi-health-app",phase!="Running"} > 0
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "Pod {{ $labels.pod }} is down"
      
      - alert: HighMemoryUsage
        expr: container_memory_working_set_bytes{namespace="bmi-health-app"} / container_spec_memory_limit_bytes > 0.9
        for: 10m
        labels:
          severity: warning
        annotations:
          summary: "High memory usage on {{ $labels.pod }}"
```

## 🧪 Testing and Verification

### 1. Verify All Components

```bash
# Check all monitoring pods
kubectl get pods -n monitoring

# Expected output:
# NAME                          READY   STATUS    RESTARTS   AGE
# prometheus-xxxxx              1/1     Running   0          5m
# loki-xxxxx                    1/1     Running   0          5m
# promtail-xxxxx                1/1     Running   0          5m
# grafana-xxxxx                 1/1     Running   0          5m
```

### 2. Test Prometheus Targets

```bash
# Port-forward Prometheus
kubectl port-forward -n monitoring svc/prometheus 9090:9090

# Visit: http://localhost:9090/targets
# All targets should be "UP"
```

### 3. Test Loki Log Ingestion

```bash
# Generate some logs
kubectl logs -n bmi-health-app -l app=backend --tail=50

# Query Loki
curl -G -s "http://localhost:3100/loki/api/v1/query" \
  --data-urlencode 'query={namespace="bmi-health-app"}' \
  | jq
```

### 4. Test Grafana Dashboards

1. Access Grafana: http://localhost:3000
2. Navigate to **Dashboards** → **Browse**
3. Open **BMI Health Application Dashboard**
4. Verify all panels show data
5. Open **Kubernetes Cluster Dashboard**
6. Verify cluster metrics appear

### 5. Generate Load for Testing

```bash
# Install hey (HTTP load generator)
go install github.com/rakyll/hey@latest

# Generate load on backend
kubectl port-forward -n bmi-health-app svc/backend 3001:3001

# Run load test
hey -z 60s -c 10 http://localhost:3001/api/health

# Monitor in Grafana dashboards
```

## 🐛 Troubleshooting

### Issue 1: Prometheus Not Scraping Targets

**Symptoms:**
- Targets show as "DOWN" in Prometheus
- No metrics in Grafana

**Solutions:**
```bash
# 1. Check Prometheus logs
kubectl logs -n monitoring -l app=prometheus

# 2. Verify RBAC permissions
kubectl get clusterrolebinding prometheus -o yaml

# 3. Check service discovery
kubectl get endpoints -n bmi-health-app

# 4. Test connectivity from Prometheus pod
kubectl exec -n monitoring -it prometheus-xxxxx -- sh
wget -O- http://backend.bmi-health-app.svc.cluster.local:3001/metrics
```

### Issue 2: Loki Not Receiving Logs

**Symptoms:**
- No logs in Grafana Explore
- Promtail shows errors

**Solutions:**
```bash
# 1. Check Promtail logs
kubectl logs -n monitoring -l app=promtail --tail=100

# 2. Verify Loki is accessible
kubectl exec -n monitoring -it promtail-xxxxx -- sh
wget -O- http://loki:3100/ready

# 3. Check Loki logs
kubectl logs -n monitoring -l app=loki

# 4. Verify log file paths
kubectl exec -n bmi-health-app backend-xxxxx -- ls -la /var/log/
```

### Issue 3: Grafana Can't Connect to Data Sources

**Symptoms:**
- Data sources show errors
- No data in dashboards

**Solutions:**
```bash
# 1. Check data source configuration
kubectl get cm -n monitoring grafana-datasources -o yaml

# 2. Test connectivity from Grafana pod
kubectl exec -n monitoring -it grafana-xxxxx -- sh
wget -O- http://prometheus:9090/-/healthy
wget -O- http://loki:3100/ready

# 3. Check Grafana logs
kubectl logs -n monitoring -l app=grafana

# 4. Verify services exist
kubectl get svc -n monitoring
```

### Issue 4: High Resource Usage

**Symptoms:**
- Monitoring pods consuming too much CPU/memory
- Cluster performance degraded

**Solutions:**
```bash
# 1. Check resource usage
kubectl top pods -n monitoring

# 2. Adjust retention periods (Prometheus)
# Edit prometheus-deployment.yaml:
# --storage.tsdb.retention.time=7d  # Reduce from 15d

# 3. Reduce scrape intervals
# Edit prometheus-config.yaml:
# scrape_interval: 30s  # Increase from 15s

# 4. Configure Loki limits
# Edit loki-config.yaml:
# ingestion_rate_mb: 5  # Reduce from 10
```

### Issue 5: Dashboard Not Showing Data

**Symptoms:**
- Dashboard loads but panels are empty
- "No data" errors

**Solutions:**
```bash
# 1. Check time range (top-right in Grafana)
# Ensure it's set to "Last 1 hour" or similar

# 2. Verify metrics exist in Prometheus
# Go to http://localhost:9090 and query:
# up{namespace="bmi-health-app"}

# 3. Check panel queries
# Edit panel → Query → Check metric names

# 4. Verify data source is selected
# Dashboard Settings → Variables → Check data source
```

## 📚 Additional Resources

### Official Documentation
- **Prometheus:** https://prometheus.io/docs/
- **Loki:** https://grafana.com/docs/loki/latest/
- **Grafana:** https://grafana.com/docs/grafana/latest/
- **Promtail:** https://grafana.com/docs/loki/latest/clients/promtail/

### Useful Tools
- **kube-prometheus-stack** (Helm): https://github.com/prometheus-community/helm-charts
- **Grafana Dashboards**: https://grafana.com/grafana/dashboards/
- **PromQL Cheat Sheet**: https://promlabs.com/promql-cheat-sheet/
- **LogQL Cheat Sheet**: https://megamorf.gitlab.io/cheat-sheets/loki/

### Example Queries

**PromQL Cookbook:**
- https://github.com/prometheus/prometheus/wiki/Default-port-allocations
- https://awesome-prometheus-alerts.grep.to/rules

**LogQL Patterns:**
- https://grafana.com/docs/loki/latest/logql/log_queries/

## 🎯 Success Criteria

✅ **All monitoring components deployed and running**
- Prometheus scraping metrics from all targets
- Loki receiving logs from all pods
- Promtail DaemonSet running on all nodes
- Grafana accessible with both dashboards

✅ **Metrics Collection Verified**
- Application metrics visible in Prometheus
- Kubernetes cluster metrics available
- Custom application metrics (if implemented)

✅ **Log Aggregation Working**
- Logs from all namespaces collected
- Logs searchable in Grafana Explore
- Log queries return expected results

✅ **Dashboards Functional**
- Application dashboard shows real-time metrics
- Kubernetes dashboard displays cluster health
- All panels rendering data correctly

✅ **Alerting Configured** (Optional but Recommended)
- Alert rules defined
- Alertmanager deployed
- Test alerts firing correctly

## 🚀 Next Steps

1. **Customize Dashboards**
   - Add business metrics (BMI calculations, user count)
   - Create custom panels for specific KPIs
   - Set up alerts for critical thresholds

2. **Implement Application Metrics**
   - Add Prometheus client to backend
   - Expose `/metrics` endpoint
   - Track business-specific metrics

3. **Configure Alerting**
   - Deploy Alertmanager
   - Define alert rules for critical issues
   - Set up notification channels (email, Slack)

4. **Optimize for Production**
   - Add persistent storage for Prometheus and Loki
   - Configure high availability (multiple replicas)
   - Implement proper authentication and HTTPS

5. **Advanced Monitoring**
   - Add distributed tracing (Jaeger, Tempo)
   - Implement APM (Application Performance Monitoring)
   - Set up log-based alerts in Loki

---

**Congratulations! 🎉**

You have successfully completed Phase 5: Monitoring Tools. Your BMI Health Tracker application now has comprehensive observability with metrics, logs, and visualization dashboards.

**Phase 5 Status: ✅ COMPLETE**

All 5 phases of the DevOps capstone project are now complete! 🏆
