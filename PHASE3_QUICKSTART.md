# Phase 3: Quick Start & Verification Guide

**BMI & Health Tracker - Kubernetes Deployment**  
**Last Updated:** January 7, 2026

---

## 🚀 Quick Deployment Steps

### ⚠️ IMPORTANT: Kubernetes Cluster Required

**Before proceeding, you MUST have a running Kubernetes cluster!**

If you get errors like `connection refused` or `current-context is not set`, you need to set up a cluster first.

👉 **[Follow KUBERNETES_SETUP.md](KUBERNETES_SETUP.md) to set up your cluster**

**Quick Setup Options:**
- **Docker Desktop (Easiest):** Enable Kubernetes in Docker Desktop settings
- **Minikube:** Run `minikube start`
- **Cloud:** Use GKE, EKS, or AKS

---

### 1. Prerequisites Check

```powershell
# Check kubectl is installed
kubectl version --client

# Check cluster is accessible
kubectl cluster-info
# Should show: "Kubernetes control plane is running at..."
# If error: See KUBERNETES_SETUP.md

# Check current context
kubectl config current-context
# Should show: docker-desktop, minikube, or cloud cluster name
# If "current-context is not set": See KUBERNETES_SETUP.md

# Check nodes are ready
kubectl get nodes
# Should show at least one node with STATUS "Ready"
```

**If any command fails, stop here and set up your cluster first using [KUBERNETES_SETUP.md](KUBERNETES_SETUP.md)**

---

### 2. Install Required Components

#### Install Nginx Ingress Controller
```powershell
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.2/deploy/static/provider/cloud/deploy.yaml

# Wait for ingress controller to be ready
kubectl wait --namespace ingress-nginx `
  --for=condition=ready pod `
  --selector=app.kubernetes.io/component=controller `
  --timeout=120s
```

#### Install Metrics Server (for HPA)
```powershell
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml

# For Minikube/local clusters, you may need to disable TLS:
kubectl patch deployment metrics-server -n kube-system `
  --type='json' `
  -p='[{"op": "add", "path": "/spec/template/spec/containers/0/args/-", "value": "--kubelet-insecure-tls"}]'
```

---

### 3. Deploy Application (Step-by-Step)

```powershell
cd E:\Development\Server\laragon\www\devops\ostad-2025\caston_project\single-server-3tier-webapp

# Step 1: Create namespace
kubectl apply -f kubernetes/namespace.yaml

# Step 2: Create database secret
kubectl create secret generic db-credentials `
  --from-literal=postgres-password=bmipass123 `
  --namespace=bmi-health-app

# Step 3: Create ConfigMaps
kubectl apply -f kubernetes/postgresql-configmap.yaml
kubectl apply -f kubernetes/backend-configmap.yaml
kubectl apply -f kubernetes/frontend-configmap.yaml

# Step 4: Create storage and deploy PostgreSQL
kubectl apply -f kubernetes/postgresql-pvc.yaml
kubectl apply -f kubernetes/postgresql-deployment.yaml

# Wait for PostgreSQL to be ready
kubectl wait --for=condition=ready pod -l app=postgresql -n bmi-health-app --timeout=120s

# Step 5: Deploy Backend
kubectl apply -f kubernetes/backend-deployment.yaml

# Wait for Backend to be ready
kubectl wait --for=condition=ready pod -l app=backend -n bmi-health-app --timeout=120s

# Step 6: Deploy Frontend
kubectl apply -f kubernetes/frontend-deployment.yaml

# Wait for Frontend to be ready
kubectl wait --for=condition=ready pod -l app=frontend -n bmi-health-app --timeout=120s

# Step 7: Create Ingress
kubectl apply -f kubernetes/ingress.yaml

# Step 8: Apply policies
kubectl apply -f kubernetes/hpa.yaml
kubectl apply -f kubernetes/pdb.yaml
kubectl apply -f kubernetes/resource-quota.yaml
kubectl apply -f kubernetes/rbac.yaml
kubectl apply -f kubernetes/network-policy.yaml
```

---

### 4. One-Command Deployment (Alternative)

```powershell
cd E:\Development\Server\laragon\www\devops\ostad-2025\caston_project\single-server-3tier-webapp

# Create namespace
kubectl apply -f kubernetes/namespace.yaml

# Create secret
kubectl create secret generic db-credentials `
  --from-literal=postgres-password=bmipass123 `
  --namespace=bmi-health-app `
  --dry-run=client -o yaml | kubectl apply -f -

# Deploy everything (order matters!)
kubectl apply -f kubernetes/postgresql-configmap.yaml
kubectl apply -f kubernetes/backend-configmap.yaml
kubectl apply -f kubernetes/frontend-configmap.yaml
kubectl apply -f kubernetes/postgresql-pvc.yaml

# Wait a moment for PVC
Start-Sleep -Seconds 5

kubectl apply -f kubernetes/postgresql-deployment.yaml

# Wait for database
Start-Sleep -Seconds 30

kubectl apply -f kubernetes/backend-deployment.yaml
kubectl apply -f kubernetes/frontend-deployment.yaml
kubectl apply -f kubernetes/ingress.yaml
kubectl apply -f kubernetes/hpa.yaml
kubectl apply -f kubernetes/pdb.yaml
kubectl apply -f kubernetes/resource-quota.yaml
kubectl apply -f kubernetes/rbac.yaml
kubectl apply -f kubernetes/network-policy.yaml
```

---

## ✅ Verification Checklist

### ✓ 1. Check All Resources Created

```powershell
kubectl get all -n bmi-health-app
```

**Expected output:**
- 6 pods (1 postgres, 2 backend, 3 frontend)
- 3 services (postgresql, backend, frontend)
- 3 deployments (postgresql, backend, frontend)
- 3 replica sets

---

### ✓ 2. Verify Pods are Running

```powershell
kubectl get pods -n bmi-health-app
```

**All pods should show:**
- STATUS: Running
- READY: 1/1

**If any pod is not ready:**
```powershell
kubectl describe pod <pod-name> -n bmi-health-app
kubectl logs <pod-name> -n bmi-health-app
```

---

### ✓ 3. Check Services

```powershell
kubectl get svc -n bmi-health-app
```

**Expected services:**
- postgresql (ClusterIP, port 5432)
- backend (ClusterIP, port 3000)
- frontend (ClusterIP, port 80)

---

### ✓ 4. Verify ConfigMaps and Secrets

```powershell
kubectl get configmaps -n bmi-health-app
kubectl get secrets -n bmi-health-app
```

**Expected:**
- 3 ConfigMaps (postgresql-config, backend-config, frontend-config)
- 1 Secret (db-credentials)

---

### ✓ 5. Check PersistentVolumeClaim

```powershell
kubectl get pvc -n bmi-health-app
```

**Expected:**
- postgresql-pvc: STATUS should be "Bound"

---

### ✓ 6. Verify Ingress

```powershell
kubectl get ingress -n bmi-health-app

# Get detailed info
kubectl describe ingress bmi-health-ingress -n bmi-health-app
```

**Check:**
- ADDRESS field should show IP or hostname
- HOSTS should show your configured domain

---

### ✓ 7. Check HPA (Horizontal Pod Autoscaler)

```powershell
kubectl get hpa -n bmi-health-app
```

**Expected:**
- backend-hpa: TARGETS should show CPU/Memory percentages
- frontend-hpa: TARGETS should show CPU/Memory percentages

**If showing `<unknown>`, metrics-server needs time or configuration**

---

### ✓ 8. Verify Pod Disruption Budgets

```powershell
kubectl get pdb -n bmi-health-app
```

**Expected:**
- backend-pdb: MIN AVAILABLE = 1
- frontend-pdb: MIN AVAILABLE = 2

---

### ✓ 9. Check Resource Quotas

```powershell
kubectl describe resourcequota bmi-health-quota -n bmi-health-app
```

**Verify:**
- Resource limits are shown
- Current usage is within limits

---

### ✓ 10. Verify RBAC

```powershell
kubectl get serviceaccount,role,rolebinding -n bmi-health-app
```

**Expected:**
- ServiceAccount: bmi-health-sa
- Role: bmi-health-role
- RoleBinding: bmi-health-rolebinding

---

### ✓ 11. Check Network Policies

```powershell
kubectl get networkpolicies -n bmi-health-app
```

**Expected:**
- backend-network-policy
- frontend-network-policy
- postgresql-network-policy

---

## 🧪 Functional Testing

### Test 1: PostgreSQL Health

```powershell
# Check PostgreSQL is responding
kubectl exec -it -n bmi-health-app deployment/postgresql -- pg_isready -U bmiuser

# Expected output: accepting connections
```

---

### Test 2: Backend Health Endpoint

```powershell
# Test from within cluster
kubectl run -it --rm curl-test --image=curlimages/curl --restart=Never -n bmi-health-app -- curl -s http://backend:3000/api/health

# Expected output: {"status":"ok"} or similar
```

---

### Test 3: Frontend Accessibility

```powershell
# Test from within cluster
kubectl run -it --rm curl-test --image=curlimages/curl --restart=Never -n bmi-health-app -- curl -s -o /dev/null -w "%{http_code}" http://frontend:80

# Expected output: 200
```

---

### Test 4: Ingress Routing

```powershell
# Get ingress IP/hostname
kubectl get ingress -n bmi-health-app -o jsonpath='{.items[0].status.loadBalancer.ingress[0].ip}'

# For local testing with minikube
minikube service -n bmi-health-app --url frontend

# Or use kubectl port-forward
kubectl port-forward -n bmi-health-app svc/frontend 8080:80
# Then access: http://localhost:8080
```

---

### Test 5: Database Connectivity

```powershell
# Connect to PostgreSQL
kubectl exec -it -n bmi-health-app deployment/postgresql -- psql -U bmiuser -d bmi_health_db -c "\dt"

# Should list tables if migrations ran
```

---

### Test 6: Backend to Database Connection

```powershell
# Check backend logs for successful connection
kubectl logs -n bmi-health-app -l app=backend --tail=20

# Should see: "Connected to database" or similar message
```

---

### Test 7: Network Policy Enforcement

```powershell
# Test allowed connection (backend to postgresql)
kubectl exec -it -n bmi-health-app deployment/backend -- sh -c "timeout 3 nc -zv postgresql 5432"
# Expected: Connection succeeded

# Test blocked connection (frontend to postgresql directly)
kubectl exec -it -n bmi-health-app deployment/frontend -- sh -c "timeout 3 nc -zv postgresql 5432 || echo 'Connection blocked (expected)'"
# Expected: Timeout (blocked by network policy)
```

---

### Test 8: Auto-scaling (HPA)

```powershell
# Check current HPA status
kubectl get hpa -n bmi-health-app

# Generate load on backend
kubectl run -it --rm load-generator --image=busybox --restart=Never -n bmi-health-app -- /bin/sh -c "while true; do wget -q -O- http://backend:3000/api/health; done"

# In another terminal, watch HPA scale
kubectl get hpa -n bmi-health-app --watch

# After a few minutes, you should see replicas increase
```

---

### Test 9: Pod Disruption Budget

```powershell
# Try to drain a node (if multi-node cluster)
kubectl get nodes
kubectl drain <node-name> --ignore-daemonsets --delete-emptydir-data --dry-run=client

# PDB should prevent draining if it would violate minAvailable
```

---

### Test 10: Rolling Update

```powershell
# Trigger a rolling update
kubectl set image deployment/backend backend=mdsarowaralam/bmi-health-backend:v2 -n bmi-health-app

# Watch the rollout
kubectl rollout status deployment/backend -n bmi-health-app

# Check rollout history
kubectl rollout history deployment/backend -n bmi-health-app

# Rollback if needed
kubectl rollout undo deployment/backend -n bmi-health-app
```

---

## 📊 Monitoring Commands

### Real-time Pod Monitoring

```powershell
# Watch all pods
kubectl get pods -n bmi-health-app --watch

# Watch with wide output
kubectl get pods -n bmi-health-app -o wide --watch
```

---

### Resource Usage

```powershell
# Check pod resource usage
kubectl top pods -n bmi-health-app

# Check node resource usage
kubectl top nodes
```

---

### Events Monitoring

```powershell
# Watch events in real-time
kubectl get events -n bmi-health-app --watch

# Show recent events sorted by time
kubectl get events -n bmi-health-app --sort-by='.lastTimestamp'
```

---

### Log Streaming

```powershell
# Stream logs from all backend pods
kubectl logs -n bmi-health-app -l app=backend -f

# Stream logs from all frontend pods
kubectl logs -n bmi-health-app -l app=frontend -f

# Stream logs from PostgreSQL
kubectl logs -n bmi-health-app -l app=postgresql -f
```

---

## 🐛 Common Issues & Solutions

### Issue 1: Pods in Pending State

**Cause:** Insufficient cluster resources or PVC not bound

**Solution:**
```powershell
# Check pod events
kubectl describe pod <pod-name> -n bmi-health-app

# Check node resources
kubectl describe nodes

# Check PVC status
kubectl get pvc -n bmi-health-app
```

---

### Issue 2: ImagePullBackOff

**Cause:** Docker image not found or registry authentication failed

**Solution:**
```powershell
# Check exact error
kubectl describe pod <pod-name> -n bmi-health-app

# Verify image exists
docker pull mdsarowaralam/bmi-health-backend:latest

# Update image in deployment
kubectl set image deployment/backend backend=<correct-image> -n bmi-health-app
```

---

### Issue 3: CrashLoopBackOff

**Cause:** Application crashes on startup

**Solution:**
```powershell
# Check application logs
kubectl logs <pod-name> -n bmi-health-app --previous

# Check environment variables
kubectl exec -it <pod-name> -n bmi-health-app -- env | grep DB_
```

---

### Issue 4: Service Not Accessible

**Cause:** Service selector mismatch or pod not ready

**Solution:**
```powershell
# Check service endpoints
kubectl get endpoints backend -n bmi-health-app

# Verify pod labels match service selector
kubectl get pods -n bmi-health-app --show-labels
kubectl describe svc backend -n bmi-health-app
```

---

### Issue 5: HPA Showing `<unknown>`

**Cause:** Metrics server not ready or resource requests not defined

**Solution:**
```powershell
# Check metrics server
kubectl get pods -n kube-system | grep metrics-server

# Test metrics API
kubectl top pods -n bmi-health-app

# Verify resource requests are defined
kubectl describe deployment backend -n bmi-health-app | grep -A 5 "Requests:"
```

---

### Issue 6: Ingress Not Working

**Cause:** Ingress controller not installed or wrong domain

**Solution:**
```powershell
# Check ingress controller
kubectl get pods -n ingress-nginx

# Check ingress configuration
kubectl describe ingress bmi-health-ingress -n bmi-health-app

# For local testing, use port-forward instead
kubectl port-forward -n bmi-health-app svc/frontend 8080:80
```

---

## 📋 Complete Deliverables Checklist

### Phase 3 Deliverables - All Complete ✅

| # | Deliverable | File | Verified |
|---|-------------|------|----------|
| 1 | Namespace | `kubernetes/namespace.yaml` | ☐ |
| 2 | PostgreSQL ConfigMap | `kubernetes/postgresql-configmap.yaml` | ☐ |
| 3 | Backend ConfigMap | `kubernetes/backend-configmap.yaml` | ☐ |
| 4 | Frontend ConfigMap | `kubernetes/frontend-configmap.yaml` | ☐ |
| 5 | PostgreSQL PVC | `kubernetes/postgresql-pvc.yaml` | ☐ |
| 6 | PostgreSQL Deployment & Service | `kubernetes/postgresql-deployment.yaml` | ☐ |
| 7 | Backend Deployment & Service | `kubernetes/backend-deployment.yaml` | ☐ |
| 8 | Frontend Deployment & Service | `kubernetes/frontend-deployment.yaml` | ☐ |
| 9 | Ingress Configuration | `kubernetes/ingress.yaml` | ☐ |
| 10 | Horizontal Pod Autoscalers | `kubernetes/hpa.yaml` | ☐ |
| 11 | Pod Disruption Budgets | `kubernetes/pdb.yaml` | ☐ |
| 12 | Resource Quotas & Limits | `kubernetes/resource-quota.yaml` | ☐ |
| 13 | RBAC (ServiceAccount, Role, RoleBinding) | `kubernetes/rbac.yaml` | ☐ |
| 14 | Network Policies | `kubernetes/network-policy.yaml` | ☐ |
| 15 | Architecture Diagram | `Kubernetes_Architecture.md` | ☐ |
| 16 | Complete Documentation | `Kubernetes_Architecture.md` | ☐ |

---

## 🎯 Final Verification Script

Save this as `verify-phase3.ps1`:

```powershell
# Phase 3 Verification Script
Write-Host "=== Phase 3 Kubernetes Deployment Verification ===" -ForegroundColor Cyan
Write-Host ""

# Check namespace
Write-Host "1. Checking Namespace..." -ForegroundColor Yellow
kubectl get namespace bmi-health-app
Write-Host ""

# Check all resources
Write-Host "2. Checking All Resources..." -ForegroundColor Yellow
kubectl get all -n bmi-health-app
Write-Host ""

# Check ConfigMaps and Secrets
Write-Host "3. Checking ConfigMaps and Secrets..." -ForegroundColor Yellow
kubectl get configmaps,secrets -n bmi-health-app
Write-Host ""

# Check PVC
Write-Host "4. Checking Persistent Volume Claims..." -ForegroundColor Yellow
kubectl get pvc -n bmi-health-app
Write-Host ""

# Check Ingress
Write-Host "5. Checking Ingress..." -ForegroundColor Yellow
kubectl get ingress -n bmi-health-app
Write-Host ""

# Check HPA
Write-Host "6. Checking HPA..." -ForegroundColor Yellow
kubectl get hpa -n bmi-health-app
Write-Host ""

# Check PDB
Write-Host "7. Checking Pod Disruption Budgets..." -ForegroundColor Yellow
kubectl get pdb -n bmi-health-app
Write-Host ""

# Check Network Policies
Write-Host "8. Checking Network Policies..." -ForegroundColor Yellow
kubectl get networkpolicies -n bmi-health-app
Write-Host ""

# Check Resource Quotas
Write-Host "9. Checking Resource Quotas..." -ForegroundColor Yellow
kubectl get resourcequota -n bmi-health-app
Write-Host ""

# Check pod status
Write-Host "10. Checking Pod Health..." -ForegroundColor Yellow
$pods = kubectl get pods -n bmi-health-app -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.phase}{"\t"}{.status.conditions[?(@.type=="Ready")].status}{"\n"}{end}'
Write-Host $pods
Write-Host ""

# Test backend health
Write-Host "11. Testing Backend Health..." -ForegroundColor Yellow
kubectl run curl-test --image=curlimages/curl --restart=Never -n bmi-health-app --rm -it -- curl -s http://backend:3000/api/health
Write-Host ""

Write-Host "=== Verification Complete ===" -ForegroundColor Green
Write-Host ""
Write-Host "If all checks passed, Phase 3 is successfully deployed!" -ForegroundColor Green
```

**Run it:**
```powershell
.\verify-phase3.ps1
```

---

## 🎓 Summary

**Phase 3 Complete!** ✅

You now have:
- ✅ 14 Kubernetes manifest files
- ✅ Production-ready 3-tier architecture
- ✅ High availability (multiple replicas)
- ✅ Auto-scaling (HPA)
- ✅ Security (Network Policies, RBAC)
- ✅ Complete verification guide

**Next:** Phase 4 - Secret Management

---

**Last Updated:** January 7, 2026  
**Status:** Phase 3 COMPLETE ✅
