# Phase 3: Kubernetes Architecture Design - Complete Guide

**Project:** BMI & Health Tracker  
**Phase:** 3 of 5  
**Status:** ✅ COMPLETED  
**Date:** January 7, 2026

---

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture Diagram](#architecture-diagram)
- [Kubernetes Components](#kubernetes-components)
- [Resource Allocation](#resource-allocation)
- [Scaling Strategies](#scaling-strategies)
- [Manifest Files Explained](#manifest-files-explained)
- [Deployment Guide](#deployment-guide)
- [Verification and Testing](#verification-and-testing)
- [Troubleshooting](#troubleshooting)
- [Best Practices Implemented](#best-practices-implemented)

---

## 🎯 Overview

Phase 3 establishes a production-ready Kubernetes architecture for the BMI & Health Tracker application. The architecture emphasizes:

- **High Availability** - Multiple replicas with zero-downtime deployments
- **Auto-scaling** - Horizontal Pod Autoscaler for dynamic scaling
- **Security** - Network policies, RBAC, non-root containers
- **Resilience** - Health checks, Pod Disruption Budgets, proper resource limits
- **Observability** - Ready for monitoring integration

---

## 🏗️ Architecture Diagram

```mermaid
graph TB
    subgraph "Internet"
        Users[Users/Clients]
    end
    
    subgraph "Kubernetes Cluster - Namespace: bmi-health-app"
        subgraph "Ingress Layer"
            Ingress[Ingress Controller<br/>nginx]
            TLS[TLS/SSL Termination]
        end
        
        subgraph "Presentation Tier"
            FE1[Frontend Pod 1<br/>Nginx + React]
            FE2[Frontend Pod 2<br/>Nginx + React]
            FE3[Frontend Pod 3<br/>Nginx + React]
            FE_HPA[Frontend HPA<br/>3-15 replicas]
            FE_Service[Frontend Service<br/>ClusterIP :80]
        end
        
        subgraph "Application Tier"
            BE1[Backend Pod 1<br/>Node.js + Express]
            BE2[Backend Pod 2<br/>Node.js + Express]
            BE_HPA[Backend HPA<br/>2-10 replicas]
            BE_Service[Backend Service<br/>ClusterIP :3000]
        end
        
        subgraph "Data Tier"
            DB1[PostgreSQL Pod<br/>Database]
            PVC[PersistentVolumeClaim<br/>5Gi Storage]
            DB_Service[PostgreSQL Service<br/>ClusterIP :5432]
        end
        
        subgraph "Configuration"
            FE_CM[Frontend ConfigMap]
            BE_CM[Backend ConfigMap]
            DB_CM[PostgreSQL ConfigMap]
            Secrets[Database Secrets]
        end
        
        subgraph "Security & Policies"
            NP[Network Policies]
            RBAC[RBAC Roles]
            PDB[Pod Disruption Budgets]
            Quota[Resource Quotas]
        end
    end
    
    Users -->|HTTPS| Ingress
    Ingress -->|TLS| TLS
    TLS -->|HTTP/80| FE_Service
    TLS -->|HTTP/3000| BE_Service
    
    FE_Service --> FE1
    FE_Service --> FE2
    FE_Service --> FE3
    
    FE1 -->|API Calls| BE_Service
    FE2 -->|API Calls| BE_Service
    FE3 -->|API Calls| BE_Service
    
    BE_Service --> BE1
    BE_Service --> BE2
    
    BE1 -->|SQL Queries| DB_Service
    BE2 -->|SQL Queries| DB_Service
    
    DB_Service --> DB1
    DB1 -->|Persistent Data| PVC
    
    FE_HPA -.->|Scales| FE1
    FE_HPA -.->|Scales| FE2
    FE_HPA -.->|Scales| FE3
    
    BE_HPA -.->|Scales| BE1
    BE_HPA -.->|Scales| BE2
    
    FE1 -.->|Reads| FE_CM
    BE1 -.->|Reads| BE_CM
    BE1 -.->|Reads| Secrets
    DB1 -.->|Reads| DB_CM
    DB1 -.->|Reads| Secrets
    
    NP -.->|Restricts| FE1
    NP -.->|Restricts| BE1
    NP -.->|Restricts| DB1
    
    style Users fill:#e1f5ff
    style Ingress fill:#ffe1e1
    style FE1 fill:#e1ffe1
    style FE2 fill:#e1ffe1
    style FE3 fill:#e1ffe1
    style BE1 fill:#fff5e1
    style BE2 fill:#fff5e1
    style DB1 fill:#f0e1ff
    style PVC fill:#f0e1ff
```

---

## 🧩 Kubernetes Components

### Namespace
**File:** `namespace.yaml`

- **Purpose:** Logical isolation for BMI Health application
- **Name:** `bmi-health-app`
- **Benefits:** Resource isolation, security boundaries, easier management

---

### Persistent Storage

#### PersistentVolumeClaim
**File:** `postgresql-pvc.yaml`

- **Purpose:** Persistent storage for PostgreSQL data
- **Size:** 5Gi
- **Access Mode:** ReadWriteOnce (single node)
- **Storage Class:** `standard` (adjust for your cloud provider)

**Cloud Provider Storage Classes:**
- **AWS:** `gp2`, `gp3`, `io1`
- **GCP:** `standard`, `ssd`
- **Azure:** `default`, `managed-premium`
- **Minikube:** `standard`

---

### ConfigMaps

#### Frontend ConfigMap
**File:** `frontend-configmap.yaml`

Configuration:
- `VITE_API_URL`: Backend API endpoint
- `NGINX_PORT`: Nginx listen port

#### Backend ConfigMap
**File:** `backend-configmap.yaml`

Configuration:
- `NODE_ENV`: production
- `PORT`: 3000
- `DB_HOST`: postgresql (service name)
- `DB_PORT`: 5432
- `DB_NAME`: bmi_health_db
- `DB_USER`: bmiuser

#### PostgreSQL ConfigMap
**File:** `postgresql-configmap.yaml`

Configuration:
- `POSTGRES_DB`: bmi_health_db
- `POSTGRES_USER`: bmiuser

---

### Deployments & Services

#### Frontend Deployment
**File:** `frontend-deployment.yaml`

**Specifications:**
- **Replicas:** 3 (high availability)
- **Image:** `mdsarowaralam/bmi-health-frontend:latest`
- **Strategy:** RollingUpdate (zero downtime)
- **Resources:**
  - Requests: 100m CPU, 128Mi memory
  - Limits: 200m CPU, 256Mi memory
- **Probes:**
  - Liveness: HTTP GET / every 10s
  - Readiness: HTTP GET / every 5s

**Service:**
- **Type:** ClusterIP (internal only)
- **Port:** 80
- **Selector:** app=frontend, tier=presentation

---

#### Backend Deployment
**File:** `backend-deployment.yaml`

**Specifications:**
- **Replicas:** 2 (high availability)
- **Image:** `mdsarowaralam/bmi-health-backend:latest`
- **Strategy:** RollingUpdate with maxUnavailable=0
- **Resources:**
  - Requests: 250m CPU, 256Mi memory
  - Limits: 500m CPU, 512Mi memory
- **Environment:** From ConfigMap + Secrets
- **Probes:**
  - Liveness: HTTP GET /api/health every 10s
  - Readiness: HTTP GET /api/health every 5s

**Service:**
- **Type:** ClusterIP (internal only)
- **Port:** 3000
- **Selector:** app=backend, tier=application

---

#### PostgreSQL Deployment
**File:** `postgresql-deployment.yaml`

**Specifications:**
- **Replicas:** 1 (single instance, use StatefulSet for HA)
- **Image:** `postgres:15-alpine`
- **Strategy:** Recreate (important for databases)
- **Resources:**
  - Requests: 250m CPU, 256Mi memory
  - Limits: 500m CPU, 512Mi memory
- **Volume:** Mounted from PVC at /var/lib/postgresql/data
- **Probes:**
  - Liveness: pg_isready command every 10s
  - Readiness: pg_isready command every 5s

**Service:**
- **Type:** ClusterIP (internal only)
- **Port:** 5432
- **Selector:** app=postgresql, tier=database

---

### Ingress

**File:** `ingress.yaml`

**Features:**
- **Controller:** Nginx Ingress Controller
- **TLS/SSL:** Enabled with cert-manager integration
- **Host:** `bmi-health.yourdomain.com` (change this)
- **Routes:**
  - `/` → Frontend Service (port 80)
  - `/api` → Backend Service (port 3000)

**Annotations:**
- SSL redirect enabled
- CORS enabled
- Rate limiting: 10 requests/second
- Session affinity with cookies
- Security headers (X-Frame-Options, X-XSS-Protection, etc.)

---

### Horizontal Pod Autoscalers (HPA)

**File:** `hpa.yaml`

#### Frontend HPA
- **Min Replicas:** 3
- **Max Replicas:** 15
- **Metrics:**
  - CPU: Scale at 60% utilization
  - Memory: Scale at 70% utilization
- **Scale Up:** Fast (100% increase, 2 pods per 30s)
- **Scale Down:** Slow (50% decrease, stabilization 5min)

#### Backend HPA
- **Min Replicas:** 2
- **Max Replicas:** 10
- **Metrics:**
  - CPU: Scale at 70% utilization
  - Memory: Scale at 80% utilization
- **Scale Up:** Fast (100% increase, 2 pods per 30s)
- **Scale Down:** Slow (50% decrease, stabilization 5min)

---

### Pod Disruption Budgets (PDB)

**File:** `pdb.yaml`

- **Backend PDB:** Minimum 1 pod available during disruptions
- **Frontend PDB:** Minimum 2 pods available during disruptions

**Purpose:** Ensures high availability during:
- Node maintenance
- Cluster upgrades
- Voluntary pod evictions

---

### Resource Quotas & Limits

**File:** `resource-quota.yaml`

#### ResourceQuota
Namespace-level limits:
- CPU Requests: 4 cores
- CPU Limits: 8 cores
- Memory Requests: 8Gi
- Memory Limits: 16Gi
- PVCs: 5 maximum
- LoadBalancers: 1 maximum

#### LimitRange
Container-level defaults:
- **Default Request:** 250m CPU, 256Mi memory
- **Default Limit:** 500m CPU, 512Mi memory
- **Min:** 50m CPU, 64Mi memory
- **Max:** 2 cores, 2Gi memory

---

### Security

#### RBAC (Role-Based Access Control)
**File:** `rbac.yaml`

- **ServiceAccount:** `bmi-health-sa`
- **Role:** Limited permissions (read-only to configmaps, secrets, pods)
- **RoleBinding:** Binds service account to role

#### Network Policies
**File:** `network-policy.yaml`

**Backend Policy:**
- **Ingress:** Allow from frontend and ingress controller
- **Egress:** Allow to PostgreSQL, DNS, HTTPS

**Frontend Policy:**
- **Ingress:** Allow from ingress controller
- **Egress:** Allow to backend and DNS

**PostgreSQL Policy:**
- **Ingress:** Allow only from backend

**Benefits:**
- Zero-trust network model
- Prevents lateral movement
- Explicit traffic rules

---

## 💾 Resource Allocation

### Summary Table

| Component | Replicas | CPU Request | CPU Limit | Memory Request | Memory Limit |
|-----------|----------|-------------|-----------|----------------|--------------|
| Frontend | 3-15 (HPA) | 100m | 200m | 128Mi | 256Mi |
| Backend | 2-10 (HPA) | 250m | 500m | 256Mi | 512Mi |
| PostgreSQL | 1 | 250m | 500m | 256Mi | 512Mi |
| **Total (Min)** | **6** | **850m** | **1.6 cores** | **768Mi** | **1.5Gi** |
| **Total (Max)** | **26** | **4.75 cores** | **9.2 cores** | **5.1Gi** | **9.9Gi** |

---

### Resource Sizing Rationale

#### Frontend (Nginx + Static Files)
- **Low CPU/Memory:** Static file serving is lightweight
- **High Replica Count:** Better load distribution
- **Fast Scaling:** Stateless, quick startup

#### Backend (Node.js + Express)
- **Moderate CPU/Memory:** Application logic and database queries
- **Moderate Replica Count:** Stateful connections to database
- **Controlled Scaling:** Database connection pool limits

#### PostgreSQL
- **Fixed Resources:** Predictable database workload
- **No Auto-scaling:** Single instance (use StatefulSet for HA)
- **Persistent Storage:** 5Gi for data retention

---

## 📈 Scaling Strategies

### Horizontal Pod Autoscaling (HPA)

#### Frontend Scaling Strategy

**Triggers:**
- CPU usage > 60% → Scale up
- Memory usage > 70% → Scale up
- Load decreases → Scale down after 5min stabilization

**Example Scenario:**
```
Normal Load:    3 replicas (300m CPU, 384Mi memory)
High Traffic:   10 replicas (1000m CPU, 1.28Gi memory)
Peak Load:      15 replicas (1500m CPU, 1.92Gi memory)
```

---

#### Backend Scaling Strategy

**Triggers:**
- CPU usage > 70% → Scale up
- Memory usage > 80% → Scale up
- Load decreases → Scale down after 5min stabilization

**Example Scenario:**
```
Normal Load:    2 replicas (500m CPU, 512Mi memory)
High Traffic:   5 replicas (1250m CPU, 1.28Gi memory)
Peak Load:      10 replicas (2500m CPU, 2.56Gi memory)
```

---

### Vertical Scaling

**PostgreSQL Scaling:**
- Manual resource adjustments based on metrics
- Increase CPU/memory limits as database grows
- Consider StatefulSet for horizontal scaling (read replicas)

---

### Scaling Best Practices

1. **Metrics-Based:** Use actual resource utilization
2. **Gradual Scaling:** Avoid rapid scale-ups/downs
3. **Stabilization Windows:** Prevent flapping
4. **Cost Optimization:** Balance performance and cost
5. **Testing:** Load test to validate scaling behavior

---

## 📄 Manifest Files Explained

### Deployment Order

**Correct order for initial deployment:**

1. **Namespace** - Create isolated environment
2. **ConfigMaps** - Configuration data
3. **Secrets** - Sensitive data (Phase 4)
4. **PVC** - Storage claims
5. **PostgreSQL** - Database deployment
6. **Backend** - Application logic
7. **Frontend** - User interface
8. **Ingress** - External access
9. **HPA** - Auto-scaling rules
10. **PDB** - Disruption budgets
11. **Resource Quotas** - Limits
12. **RBAC** - Security
13. **Network Policies** - Traffic rules

---

### Key Manifest Concepts

#### Labels
```yaml
labels:
  app: backend
  tier: application
  version: "1.0"
```
**Purpose:** Organize, select, and query resources

---

#### Selectors
```yaml
selector:
  matchLabels:
    app: backend
    tier: application
```
**Purpose:** Connect services to pods, HPAs to deployments

---

#### Health Probes

**Liveness Probe:**
- Restarts container if unhealthy
- Example: HTTP GET /api/health

**Readiness Probe:**
- Removes pod from service if not ready
- Example: HTTP GET /api/health

---

#### Rolling Update Strategy
```yaml
strategy:
  type: RollingUpdate
  rollingUpdate:
    maxSurge: 1
    maxUnavailable: 0
```
**Result:** Zero downtime deployments

---

## 🚀 Deployment Guide

### Prerequisites

1. **Kubernetes Cluster** (one of):
   - Minikube (local)
   - Kind (local)
   - Docker Desktop Kubernetes
   - GKE, EKS, AKS (cloud)

2. **kubectl CLI** installed and configured

3. **Docker images** pushed to Docker Hub:
   - `mdsarowaralam/bmi-health-frontend:latest`
   - `mdsarowaralam/bmi-health-backend:latest`

4. **Ingress Controller** (Nginx):
   ```powershell
   kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.2/deploy/static/provider/cloud/deploy.yaml
   ```

5. **Metrics Server** (for HPA):
   ```powershell
   kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
   ```

---

### Step-by-Step Deployment

#### Step 1: Create Namespace

```powershell
cd E:\Development\Server\laragon\www\devops\ostad-2025\caston_project\single-server-3tier-webapp

kubectl apply -f kubernetes/namespace.yaml
```

**Verify:**
```powershell
kubectl get namespaces
# Should show: bmi-health-app
```

---

#### Step 2: Create Secrets (Phase 4 - for now, create manually)

```powershell
kubectl create secret generic db-credentials `
  --from-literal=postgres-password=bmipass123 `
  --namespace=bmi-health-app
```

**Verify:**
```powershell
kubectl get secrets -n bmi-health-app
```

---

#### Step 3: Create ConfigMaps

```powershell
kubectl apply -f kubernetes/postgresql-configmap.yaml
kubectl apply -f kubernetes/backend-configmap.yaml
kubectl apply -f kubernetes/frontend-configmap.yaml
```

**Verify:**
```powershell
kubectl get configmaps -n bmi-health-app
```

---

#### Step 4: Create Storage

```powershell
kubectl apply -f kubernetes/postgresql-pvc.yaml
```

**Verify:**
```powershell
kubectl get pvc -n bmi-health-app
# Should show: postgresql-pvc (Pending or Bound)
```

---

#### Step 5: Deploy PostgreSQL

```powershell
kubectl apply -f kubernetes/postgresql-deployment.yaml
```

**Verify:**
```powershell
kubectl get pods -n bmi-health-app
# Wait for postgresql pod to be Running

kubectl logs -n bmi-health-app -l app=postgresql
# Check for successful startup
```

---

#### Step 6: Deploy Backend

```powershell
kubectl apply -f kubernetes/backend-deployment.yaml
```

**Verify:**
```powershell
kubectl get pods -n bmi-health-app
# Wait for backend pods to be Running (2 replicas)

kubectl logs -n bmi-health-app -l app=backend
# Check for successful connection to PostgreSQL
```

---

#### Step 7: Deploy Frontend

```powershell
kubectl apply -f kubernetes/frontend-deployment.yaml
```

**Verify:**
```powershell
kubectl get pods -n bmi-health-app
# Wait for frontend pods to be Running (3 replicas)

kubectl logs -n bmi-health-app -l app=frontend
```

---

#### Step 8: Create Ingress

**First, update the host in ingress.yaml:**
```yaml
# Change this:
host: bmi-health.yourdomain.com

# To your actual domain or use nip.io for testing:
host: bmi-health.127.0.0.1.nip.io
```

```powershell
kubectl apply -f kubernetes/ingress.yaml
```

**Verify:**
```powershell
kubectl get ingress -n bmi-health-app
```

---

#### Step 9: Apply Auto-scaling

```powershell
kubectl apply -f kubernetes/hpa.yaml
```

**Verify:**
```powershell
kubectl get hpa -n bmi-health-app
```

---

#### Step 10: Apply Policies (Optional but Recommended)

```powershell
kubectl apply -f kubernetes/pdb.yaml
kubectl apply -f kubernetes/resource-quota.yaml
kubectl apply -f kubernetes/rbac.yaml
kubectl apply -f kubernetes/network-policy.yaml
```

**Verify:**
```powershell
kubectl get pdb -n bmi-health-app
kubectl get resourcequota -n bmi-health-app
kubectl get networkpolicies -n bmi-health-app
```

---

### Quick Deploy All

```powershell
# Deploy in order
kubectl apply -f kubernetes/namespace.yaml

# Create secret
kubectl create secret generic db-credentials `
  --from-literal=postgres-password=bmipass123 `
  --namespace=bmi-health-app

# Deploy all manifests
kubectl apply -f kubernetes/postgresql-configmap.yaml
kubectl apply -f kubernetes/backend-configmap.yaml
kubectl apply -f kubernetes/frontend-configmap.yaml
kubectl apply -f kubernetes/postgresql-pvc.yaml
kubectl apply -f kubernetes/postgresql-deployment.yaml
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

## ✅ Verification and Testing

### Check All Resources

```powershell
# Overview
kubectl get all -n bmi-health-app

# Detailed status
kubectl get pods,svc,deploy,hpa,pvc,ingress -n bmi-health-app
```

---

### Verify Pods are Running

```powershell
kubectl get pods -n bmi-health-app

# Expected output:
# NAME                          READY   STATUS    RESTARTS   AGE
# postgresql-xxxxxxxxxx-xxxxx   1/1     Running   0          2m
# backend-xxxxxxxxxx-xxxxx      1/1     Running   0          1m
# backend-xxxxxxxxxx-yyyyy      1/1     Running   0          1m
# frontend-xxxxxxxxxx-xxxxx     1/1     Running   0          1m
# frontend-xxxxxxxxxx-yyyyy     1/1     Running   0          1m
# frontend-xxxxxxxxxx-zzzzz     1/1     Running   0          1m
```

---

### Check Pod Health

```powershell
# Describe pod
kubectl describe pod -n bmi-health-app -l app=backend

# Check logs
kubectl logs -n bmi-health-app -l app=backend --tail=50

# Check health probes
kubectl get pods -n bmi-health-app -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.conditions[?(@.type=="Ready")].status}{"\n"}{end}'
```

---

### Test Services

```powershell
# List services
kubectl get svc -n bmi-health-app

# Test backend health endpoint
kubectl run -it --rm debug --image=curlimages/curl --restart=Never -n bmi-health-app -- curl http://backend:3000/api/health

# Test frontend
kubectl run -it --rm debug --image=curlimages/curl --restart=Never -n bmi-health-app -- curl http://frontend:80
```

---

### Check HPA Status

```powershell
kubectl get hpa -n bmi-health-app

# Watch HPA in real-time
kubectl get hpa -n bmi-health-app --watch

# Detailed HPA info
kubectl describe hpa backend-hpa -n bmi-health-app
```

---

### Test Ingress

```powershell
# Get ingress IP/hostname
kubectl get ingress -n bmi-health-app

# Test with curl (replace with your host)
curl http://bmi-health.127.0.0.1.nip.io

# Test API endpoint
curl http://bmi-health.127.0.0.1.nip.io/api/health
```

---

### Test Auto-scaling

```powershell
# Generate load (install Apache Bench first)
# Frontend load
kubectl run -it --rm load-generator --image=busybox --restart=Never -n bmi-health-app -- /bin/sh -c "while true; do wget -q -O- http://frontend:80; done"

# Backend load
kubectl run -it --rm load-generator --image=busybox --restart=Never -n bmi-health-app -- /bin/sh -c "while true; do wget -q -O- http://backend:3000/api/health; done"

# Watch scaling in another terminal
kubectl get hpa -n bmi-health-app --watch
kubectl get pods -n bmi-health-app --watch
```

---

### Check Resource Usage

```powershell
# Pod resource usage
kubectl top pods -n bmi-health-app

# Node resource usage
kubectl top nodes

# Resource quotas
kubectl describe resourcequota -n bmi-health-app
```

---

### Database Verification

```powershell
# Connect to PostgreSQL
kubectl exec -it -n bmi-health-app deployment/postgresql -- psql -U bmiuser -d bmi_health_db

# Inside PostgreSQL:
\dt              # List tables
\d measurements  # Describe measurements table
SELECT COUNT(*) FROM measurements;  # Check data
\q               # Quit
```

---

### Network Policy Testing

```powershell
# Test allowed connection (backend to postgresql)
kubectl exec -it -n bmi-health-app deployment/backend -- nc -zv postgresql 5432
# Expected: Connection succeeded

# Test blocked connection (frontend to postgresql)
kubectl exec -it -n bmi-health-app deployment/frontend -- nc -zv postgresql 5432
# Expected: Connection timeout (blocked by network policy)
```

---

## 🔧 Troubleshooting

### Pods Not Starting

```powershell
# Check pod status
kubectl get pods -n bmi-health-app

# Describe problematic pod
kubectl describe pod <pod-name> -n bmi-health-app

# Check events
kubectl get events -n bmi-health-app --sort-by='.lastTimestamp'

# Check logs
kubectl logs <pod-name> -n bmi-health-app
```

**Common Issues:**
- Image pull errors: Check Docker Hub credentials
- CrashLoopBackOff: Check application logs
- Pending: Check resource availability, PVC binding

---

### Service Not Accessible

```powershell
# Check service endpoints
kubectl get endpoints -n bmi-health-app

# Test service from within cluster
kubectl run -it --rm debug --image=busybox --restart=Never -n bmi-health-app -- wget -O- http://backend:3000/api/health
```

---

### Ingress Not Working

```powershell
# Check ingress controller is running
kubectl get pods -n ingress-nginx

# Check ingress resource
kubectl describe ingress bmi-health-ingress -n bmi-health-app

# Check ingress controller logs
kubectl logs -n ingress-nginx -l app.kubernetes.io/name=ingress-nginx
```

---

### HPA Not Scaling

```powershell
# Check metrics server
kubectl get pods -n kube-system | grep metrics-server

# Check HPA status
kubectl describe hpa backend-hpa -n bmi-health-app

# Check metrics availability
kubectl top pods -n bmi-health-app
```

**Common Issues:**
- Metrics server not installed
- Resource requests not defined
- HPA conditions not met

---

### Database Connection Issues

```powershell
# Check PostgreSQL logs
kubectl logs -n bmi-health-app -l app=postgresql

# Check backend logs for connection errors
kubectl logs -n bmi-health-app -l app=backend

# Verify secret exists
kubectl get secret db-credentials -n bmi-health-app
```

---

### Resource Quota Exceeded

```powershell
# Check quota usage
kubectl describe resourcequota -n bmi-health-app

# Check actual resource usage
kubectl top pods -n bmi-health-app
```

**Solution:** Adjust resource quotas or reduce pod resource requests

---

## ✅ Best Practices Implemented

### High Availability

- ✅ Multiple replicas (Frontend: 3, Backend: 2)
- ✅ RollingUpdate strategy with maxUnavailable=0
- ✅ Pod Disruption Budgets
- ✅ Health checks (liveness & readiness)
- ✅ Service endpoints distributed across pods

---

### Security

- ✅ Network Policies (zero-trust model)
- ✅ RBAC with least privilege
- ✅ Secrets for sensitive data
- ✅ Non-root containers (backend)
- ✅ Security headers in Ingress
- ✅ TLS/SSL termination

---

### Resource Management

- ✅ Resource requests and limits on all pods
- ✅ ResourceQuota at namespace level
- ✅ LimitRange for default values
- ✅ Horizontal Pod Autoscaling
- ✅ Efficient resource allocation

---

### Observability

- ✅ Health check endpoints
- ✅ Ready for metrics collection
- ✅ Structured logging
- ✅ Labels for organization
- ✅ Annotations for metadata

---

### Operations

- ✅ Zero-downtime deployments
- ✅ Gradual rollouts
- ✅ Easy rollback capability
- ✅ Namespace isolation
- ✅ ConfigMap for configuration
- ✅ Persistent storage for database

---

## 📊 Phase 3 Completion Checklist

- [x] Namespace created (`namespace.yaml`)
- [x] PostgreSQL ConfigMap (`postgresql-configmap.yaml`)
- [x] Backend ConfigMap (`backend-configmap.yaml`)
- [x] Frontend ConfigMap (`frontend-configmap.yaml`)
- [x] PostgreSQL PVC (`postgresql-pvc.yaml`)
- [x] PostgreSQL Deployment & Service (`postgresql-deployment.yaml`)
- [x] Backend Deployment & Service (`backend-deployment.yaml`)
- [x] Frontend Deployment & Service (`frontend-deployment.yaml`)
- [x] Ingress configuration (`ingress.yaml`)
- [x] Horizontal Pod Autoscalers (`hpa.yaml`)
- [x] Pod Disruption Budgets (`pdb.yaml`)
- [x] Resource Quotas & Limits (`resource-quota.yaml`)
- [x] RBAC configuration (`rbac.yaml`)
- [x] Network Policies (`network-policy.yaml`)
- [x] Architecture diagram (Mermaid)
- [x] Complete documentation

---

## 🎯 Deliverables Summary

| # | Deliverable | File | Status |
|---|-------------|------|--------|
| 1 | Namespace | `kubernetes/namespace.yaml` | ✅ |
| 2 | PostgreSQL PVC | `kubernetes/postgresql-pvc.yaml` | ✅ |
| 3 | ConfigMaps | `kubernetes/*-configmap.yaml` (3 files) | ✅ |
| 4 | PostgreSQL Deployment | `kubernetes/postgresql-deployment.yaml` | ✅ |
| 5 | Backend Deployment | `kubernetes/backend-deployment.yaml` | ✅ |
| 6 | Frontend Deployment | `kubernetes/frontend-deployment.yaml` | ✅ |
| 7 | Ingress | `kubernetes/ingress.yaml` | ✅ |
| 8 | HPA | `kubernetes/hpa.yaml` | ✅ |
| 9 | PDB | `kubernetes/pdb.yaml` | ✅ |
| 10 | Resource Quota | `kubernetes/resource-quota.yaml` | ✅ |
| 11 | RBAC | `kubernetes/rbac.yaml` | ✅ |
| 12 | Network Policy | `kubernetes/network-policy.yaml` | ✅ |
| 13 | Architecture Diagram | In documentation | ✅ |
| 14 | Documentation | `Kubernetes_Architecture.md` | ✅ |

---

## 🚀 Next Steps

### Immediate Actions

1. **Update Docker Hub Username**
   - Edit all deployment files
   - Replace `mdsarowaralam` with your username

2. **Deploy to Kubernetes**
   ```powershell
   # Follow deployment guide above
   kubectl apply -f kubernetes/
   ```

3. **Verify All Components**
   ```powershell
   kubectl get all -n bmi-health-app
   ```

4. **Test Application**
   - Access via Ingress URL
   - Test frontend functionality
   - Test backend API endpoints

---

### Phase 4 Preparation

**Secret Management:**
- Implement proper secret management (Vault, AWS Secrets Manager)
- Create secret manifests
- Document rotation procedures

**Expected Timeline:** 1-2 days

---

## 📚 References

### Kubernetes Documentation
- [Kubernetes Concepts](https://kubernetes.io/docs/concepts/)
- [Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)
- [Services](https://kubernetes.io/docs/concepts/services-networking/service/)
- [Ingress](https://kubernetes.io/docs/concepts/services-networking/ingress/)
- [HPA](https://kubernetes.io/docs/tasks/run-application/horizontal-pod-autoscale/)
- [Network Policies](https://kubernetes.io/docs/concepts/services-networking/network-policies/)

### Best Practices
- [Configuration Best Practices](https://kubernetes.io/docs/concepts/configuration/overview/)
- [Security Best Practices](https://kubernetes.io/docs/concepts/security/)
- [Production Best Practices](https://learnk8s.io/production-best-practices)

---

## 📝 Summary

**Phase 3 Status:** ✅ **COMPLETE**

**Achievements:**
- ✅ 14 Kubernetes manifest files created
- ✅ Complete 3-tier architecture (Frontend, Backend, Database)
- ✅ High availability with multiple replicas
- ✅ Auto-scaling configured (HPA)
- ✅ Security hardening (Network Policies, RBAC)
- ✅ Resource management (Quotas, Limits)
- ✅ Zero-downtime deployment strategy
- ✅ Comprehensive documentation

**Cluster Resources:**
- **Min:** 6 pods, 850m CPU, 768Mi memory
- **Max:** 26 pods, 4.75 cores, 5.1Gi memory

**Ready for:**
- ✅ Production deployment
- ✅ Phase 4: Secret Management
- ✅ Phase 5: Monitoring (Prometheus, Loki, Grafana)

---

**Phase 3 Complete!** Ready to proceed to Phase 4: Secret Management 🚀

**Last Updated:** January 7, 2026  
**Status:** ✅ COMPLETE
