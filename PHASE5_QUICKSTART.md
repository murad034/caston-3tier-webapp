# Phase 5: Monitoring Tools - Quick Start Guide

## 🚀 Quick Deployment (5 Minutes)

### Prerequisites Check
```bash
# Verify cluster is running
kubectl cluster-info

# Verify application is deployed
kubectl get pods -n bmi-health-app

# Verify secrets are configured
kubectl get secrets -n bmi-health-app
```

## 📦 Deploy All Monitoring Components

### Option 1: Deploy Everything at Once
```bash
# Deploy all monitoring components
kubectl apply -f monitoring/

# Wait for all pods to be ready (2-3 minutes)
kubectl wait --for=condition=ready pod -l app=prometheus -n monitoring --timeout=300s
kubectl wait --for=condition=ready pod -l app=loki -n monitoring --timeout=300s
kubectl wait --for=condition=ready pod -l app=grafana -n monitoring --timeout=300s

# Verify all components
kubectl get all -n monitoring
```

### Option 2: Deploy Step-by-Step
```bash
# 1. Create namespace
kubectl apply -f monitoring/namespace.yaml

# 2. Deploy Prometheus
kubectl apply -f monitoring/prometheus-rbac.yaml
kubectl apply -f monitoring/prometheus-config.yaml
kubectl apply -f monitoring/prometheus-deployment.yaml

# 3. Deploy Loki
kubectl apply -f monitoring/loki-config.yaml
kubectl apply -f monitoring/loki-deployment.yaml

# 4. Deploy Promtail (log collector)
kubectl apply -f monitoring/promtail-config.yaml
kubectl apply -f monitoring/promtail-daemonset.yaml

# 5. Deploy Grafana
kubectl apply -f monitoring/grafana-datasources.yaml
kubectl apply -f monitoring/grafana-deployment.yaml
```

## 🔍 Verify Deployment

### Check All Pods Running
```bash
kubectl get pods -n monitoring

# Expected output:
# NAME                          READY   STATUS    RESTARTS   AGE
# prometheus-xxxxx              1/1     Running   0          2m
# loki-xxxxx                    1/1     Running   0          2m
# promtail-xxxxx                1/1     Running   0          2m
# grafana-xxxxx                 1/1     Running   0          2m
```

### Check Services
```bash
kubectl get svc -n monitoring

# Expected services:
# prometheus   ClusterIP   10.x.x.x    <none>   9090/TCP
# loki         ClusterIP   10.x.x.x    <none>   3100/TCP
# grafana      NodePort    10.x.x.x    <none>   3000:30000/TCP
```

## 🌐 Access Monitoring Tools

### 1. Access Prometheus
```bash
# Port-forward Prometheus
kubectl port-forward -n monitoring svc/prometheus 9090:9090

# Open browser: http://localhost:9090
```

**Test Queries:**
- Type `up` and click Execute - Should show all targets
- Go to Status → Targets - All should be "UP"

### 2. Access Loki
```bash
# Port-forward Loki
kubectl port-forward -n monitoring svc/loki 3100:3100

# Test in terminal
curl http://localhost:3100/ready
# Should return: ready
```

### 3. Access Grafana

**Method 1: NodePort (Docker Desktop/Minikube)**
```bash
# Docker Desktop: http://localhost:30000
# Minikube: http://$(minikube ip):30000
```

**Method 2: Port Forward**
```bash
kubectl port-forward -n monitoring svc/grafana 3000:3000

# Open browser: http://localhost:3000
```

**Login:**
- Username: `admin`
- Password: `admin`
- ⚠️ Change password after first login!

## 📊 Import Dashboards

### Import Application Dashboard
1. Login to Grafana
2. Click **+** (Create) → **Import**
3. Click **Upload JSON file**
4. Select `grafana/dashboards/application-dashboard.json`
5. Click **Import**

### Import Kubernetes Dashboard
1. Click **+** (Create) → **Import**
2. Click **Upload JSON file**
3. Select `grafana/dashboards/kubernetes-dashboard.json`
4. Click **Import**

## ✅ Verification Steps

### 1. Verify Prometheus Scraping
```bash
# Access Prometheus UI: http://localhost:9090
# Go to Status → Targets
# All targets should show "UP"
```

**Expected Targets:**
- ✅ prometheus (self-monitoring)
- ✅ kubernetes-apiservers
- ✅ kubernetes-nodes
- ✅ kubernetes-pods
- ✅ backend (if metrics endpoint exists)
- ✅ frontend (if metrics endpoint exists)

### 2. Verify Log Collection
```bash
# Generate some logs
kubectl logs -n bmi-health-app -l app=backend --tail=20

# Access Grafana → Explore
# Select "Loki" as data source
# Query: {namespace="bmi-health-app"}
# Should see application logs
```

### 3. Verify Dashboards
1. Navigate to **Dashboards** → **Browse**
2. Open **BMI Health Application Dashboard**
3. Verify panels show data (may take 1-2 minutes)
4. Open **Kubernetes Cluster Dashboard**
5. Verify cluster metrics appear

## 🧪 Generate Test Load

### Install Load Testing Tool
```bash
# Install hey (HTTP load generator)
go install github.com/rakyll/hey@latest

# Or use curl in a loop
```

### Generate Traffic
```bash
# Port-forward backend service
kubectl port-forward -n bmi-health-app svc/backend 3001:3001

# In another terminal, generate load
for i in {1..100}; do
  curl -s http://localhost:3001/api/health > /dev/null
  sleep 0.1
done

# Or use hey
hey -z 60s -c 10 http://localhost:3001/api/health
```

### Watch Metrics Update
1. Open Grafana Application Dashboard
2. Watch **HTTP Request Rate** panel increase
3. Check **Response Time** panel for latency
4. Monitor **CPU Usage** and **Memory Usage**

## 🔧 Common Commands

### Check Monitoring Status
```bash
# All monitoring pods
kubectl get pods -n monitoring

# Prometheus logs
kubectl logs -n monitoring -l app=prometheus --tail=50

# Loki logs
kubectl logs -n monitoring -l app=loki --tail=50

# Promtail logs (log collector)
kubectl logs -n monitoring -l app=promtail --tail=50

# Grafana logs
kubectl logs -n monitoring -l app=grafana --tail=50
```

### Restart Services
```bash
# Restart Prometheus
kubectl rollout restart deployment/prometheus -n monitoring

# Restart Loki
kubectl rollout restart deployment/loki -n monitoring

# Restart Grafana
kubectl rollout restart deployment/grafana -n monitoring

# Restart Promtail
kubectl rollout restart daemonset/promtail -n monitoring
```

### Delete and Redeploy
```bash
# Delete monitoring namespace (removes everything)
kubectl delete namespace monitoring

# Redeploy
kubectl apply -f monitoring/
```

## 🐛 Quick Troubleshooting

### Issue: Pods Not Starting
```bash
# Check pod status
kubectl describe pod -n monitoring <pod-name>

# Check events
kubectl get events -n monitoring --sort-by='.lastTimestamp'

# Check logs
kubectl logs -n monitoring <pod-name>
```

### Issue: Can't Access Grafana
```bash
# Check service
kubectl get svc -n monitoring grafana

# Check if pod is running
kubectl get pods -n monitoring -l app=grafana

# Try port-forward instead of NodePort
kubectl port-forward -n monitoring svc/grafana 3000:3000
```

### Issue: No Data in Dashboards
```bash
# 1. Verify Prometheus has targets
kubectl port-forward -n monitoring svc/prometheus 9090:9090
# Visit: http://localhost:9090/targets

# 2. Check if metrics exist
# In Prometheus UI, query: up{namespace="bmi-health-app"}

# 3. Verify Grafana data sources
# Grafana → Configuration → Data Sources
# Test both Prometheus and Loki connections
```

### Issue: No Logs in Loki
```bash
# Check Promtail is running on all nodes
kubectl get daemonset -n monitoring promtail

# Check Promtail logs for errors
kubectl logs -n monitoring -l app=promtail --tail=100

# Verify Loki is accessible
kubectl exec -n monitoring -it $(kubectl get pod -n monitoring -l app=promtail -o jsonpath='{.items[0].metadata.name}') -- wget -O- http://loki:3100/ready
```

## 📈 Next Steps

1. **Customize Dashboards**
   - Add your own panels
   - Create alerts for critical metrics
   - Save custom queries

2. **Add Application Metrics**
   - Implement Prometheus client in backend
   - Expose `/metrics` endpoint
   - Track business metrics (BMI calculations, user count)

3. **Configure Alerting**
   - Set up Alertmanager
   - Define alert rules
   - Configure notification channels

4. **Optimize for Production**
   - Add persistent storage for Prometheus
   - Use PVC for Loki data
   - Implement high availability (multiple replicas)

## 📚 Documentation

- **Full Guide:** See `Monitoring_Tools.md` for comprehensive documentation
- **Troubleshooting:** Detailed solutions in `Monitoring_Tools.md` → Troubleshooting section
- **Production Setup:** Best practices in `Monitoring_Tools.md` → Production Recommendations

## ✅ Success Checklist

- [ ] All monitoring pods running (4 total)
- [ ] Prometheus accessible at localhost:9090
- [ ] Loki accessible at localhost:3100
- [ ] Grafana accessible at localhost:3000
- [ ] Both dashboards imported successfully
- [ ] Application dashboard shows metrics
- [ ] Kubernetes dashboard shows cluster data
- [ ] Logs visible in Grafana Explore

**Congratulations! Your monitoring stack is ready! 🎉**

---

**Quick Access URLs (with port-forward):**
- Prometheus: http://localhost:9090
- Loki: http://localhost:3100
- Grafana: http://localhost:3000 (admin/admin)

**Next Phase:** All phases complete! Consider implementing CI/CD integration and production hardening.
