# Kubernetes Cluster Setup Guide for Windows & WSL

**For Phase 3 Deployment**  
**Last Updated:** January 7, 2026

---

## ⚠️ Prerequisites: You Need a Kubernetes Cluster!

Before deploying Phase 3, you must have a running Kubernetes cluster. Choose one option below.

**Note:** If you're using WSL (Windows Subsystem for Linux), see the WSL-specific instructions at the bottom of this guide.

---

## 🐳 Option 1: Docker Desktop Kubernetes (Recommended for Windows)

### Step 1: Install Docker Desktop

Download from: https://www.docker.com/products/docker-desktop/

### Step 2: Enable Kubernetes

1. Open Docker Desktop
2. Click Settings (⚙️ gear icon)
3. Navigate to **Kubernetes** tab
4. Check ✅ **Enable Kubernetes**
5. Click **Apply & Restart**
6. Wait 5-10 minutes for initial setup

### Step 3: Verify Installation

```powershell
# Check cluster is running
kubectl cluster-info

# Expected output:
# Kubernetes control plane is running at https://kubernetes.docker.internal:6443
# CoreDNS is running at https://kubernetes.docker.internal:6443/api/v1/namespaces/kube-system/services/kube-dns:dns/proxy

# Check nodes
kubectl get nodes

# Expected output:
# NAME             STATUS   ROLES           AGE   VERSION
# docker-desktop   Ready    control-plane   1m    v1.28.x
```

✅ **Pros:**
- Easy setup
- Good for local development
- Integrated with Docker
- Single-node cluster

❌ **Cons:**
- Requires Docker Desktop (not free for large enterprises)
- Resource intensive

---

## 🚀 Option 2: Minikube

### Step 1: Install Minikube

**Using Chocolatey (recommended):**
```powershell
# Install Chocolatey if not installed
Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

# Install Minikube
choco install minikube -y
```

**Manual Download:**
Download from: https://minikube.sigs.k8s.io/docs/start/

### Step 2: Start Minikube

```powershell
# Start cluster
minikube start

# This will:
# - Download Kubernetes components
# - Create a virtual machine
# - Configure kubectl

# Check status
minikube status
```

### Step 3: Verify Installation

```powershell
# Check cluster
kubectl cluster-info

# Check nodes
kubectl get nodes

# Expected output:
# NAME       STATUS   ROLES           AGE   VERSION
# minikube   Ready    control-plane   1m    v1.28.x
```

### Useful Minikube Commands

```powershell
# Stop cluster
minikube stop

# Start cluster
minikube start

# Delete cluster
minikube delete

# Access dashboard
minikube dashboard

# SSH into node
minikube ssh

# Get service URL
minikube service <service-name> -n <namespace>
```

✅ **Pros:**
- Free and open source
- Multi-driver support (Docker, Hyper-V, VirtualBox)
- Add-ons available
- Good for testing

❌ **Cons:**
- Requires hypervisor
- Extra commands needed
- Different from production

---

## ☁️ Option 3: Cloud Kubernetes (For Production Testing)

### Google Kubernetes Engine (GKE)

```powershell
# Install gcloud CLI
# Download from: https://cloud.google.com/sdk/docs/install

# Create cluster
gcloud container clusters create bmi-health-cluster `
  --num-nodes=3 `
  --machine-type=e2-medium `
  --zone=us-central1-a

# Get credentials
gcloud container clusters get-credentials bmi-health-cluster --zone=us-central1-a
```

### Amazon EKS

```powershell
# Install AWS CLI and eksctl
# Download from: https://aws.amazon.com/cli/

# Create cluster
eksctl create cluster `
  --name=bmi-health-cluster `
  --region=us-east-1 `
  --nodes=3 `
  --node-type=t3.medium
```

### Azure AKS

```powershell
# Install Azure CLI
# Download from: https://docs.microsoft.com/en-us/cli/azure/install-azure-cli

# Login
az login

# Create resource group
az group create --name bmi-health-rg --location eastus

# Create cluster
az aks create `
  --resource-group bmi-health-rg `
  --name bmi-health-cluster `
  --node-count 3 `
  --node-vm-size Standard_B2s `
  --enable-addons monitoring `
  --generate-ssh-keys

# Get credentials
az aks get-credentials --resource-group bmi-health-rg --name bmi-health-cluster
```

✅ **Pros:**
- Production-grade
- Managed service
- Scalable
- High availability

❌ **Cons:**
- Costs money
- More complex setup
- Requires cloud account

---

## 🔧 Troubleshooting

### Issue: "error: current-context is not set"

**Problem:** No cluster configured

**Solution:**
```powershell
# Check available contexts
kubectl config get-contexts

# Set context (Docker Desktop)
kubectl config use-context docker-desktop

# Or (Minikube)
kubectl config use-context minikube
```

---

### Issue: "connection refused" or "localhost:8080"

**Problem:** Cluster not running or kubectl misconfigured

**Solution:**

**For Docker Desktop:**
```powershell
# Check Docker Desktop is running
docker version

# Check Kubernetes is enabled in Docker Desktop settings
```

**For Minikube:**
```powershell
# Start minikube
minikube start

# Check status
minikube status
```

---

### Issue: "Unable to connect to the server"

**Problem:** Cluster stopped or unreachable

**Solution:**
```powershell
# Docker Desktop: Restart Docker Desktop

# Minikube: Start cluster
minikube start

# Cloud: Check cluster is running
kubectl get nodes
```

---

## ✅ Verify Your Setup

Run these commands to ensure everything is working:

```powershell
# 1. Check kubectl version
kubectl version --client

# 2. Check cluster info
kubectl cluster-info

# 3. Check nodes
kubectl get nodes

# 4. Check system pods
kubectl get pods -n kube-system

# 5. Create test namespace
kubectl create namespace test

# 6. Delete test namespace
kubectl delete namespace test
```

**All commands should work without errors.**

---

## 🚀 Ready for Phase 3 Deployment

Once your cluster is running and verified:

1. ✅ Kubernetes cluster is running
2. ✅ kubectl is configured
3. ✅ kubectl can connect to cluster
4. ✅ Nodes are in "Ready" state

**Now you can proceed with Phase 3 deployment!**

Go back to [PHASE3_QUICKSTART.md](PHASE3_QUICKSTART.md) and continue from Step 2.

---

## � WSL (Windows Subsystem for Linux) Setup

### Recommended: Docker Desktop with WSL 2 Integration

This is the **EASIEST** option for WSL users!

#### Step 1: Install Docker Desktop on Windows

1. Download Docker Desktop: https://www.docker.com/products/docker-desktop/
2. Install Docker Desktop on Windows (not in WSL)
3. Open Docker Desktop

#### Step 2: Enable WSL 2 Integration

1. Open Docker Desktop Settings
2. Go to **Resources** → **WSL Integration**
3. Enable integration with your WSL distribution (e.g., Ubuntu)
4. Enable Kubernetes:
   - Go to **Kubernetes** tab
   - Check ✅ **Enable Kubernetes**
   - Click **Apply & Restart**

#### Step 3: Configure kubectl in WSL

```bash
# In WSL terminal, verify Docker and kubectl are available
docker --version
kubectl version --client

# Check cluster (wait a few minutes after enabling Kubernetes)
kubectl cluster-info
kubectl get nodes
```

✅ **Advantages:**
- Works seamlessly with WSL
- kubectl available in both Windows and WSL
- Easy to manage via GUI
- Best performance

---

### Alternative: Install Minikube in WSL

If you don't want Docker Desktop:

#### Step 1: Install Docker in WSL

```bash
# Update packages
sudo apt-get update

# Install Docker
sudo apt-get install -y docker.io

# Start Docker service
sudo service docker start

# Add user to docker group
sudo usermod -aG docker $USER
newgrp docker

# Verify
docker --version
```

#### Step 2: Install Minikube

```bash
# Download Minikube binary
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64

# Install
sudo install minikube-linux-amd64 /usr/local/bin/minikube

# Clean up
rm minikube-linux-amd64

# Verify
minikube version
```

#### Step 3: Install kubectl

```bash
# Download kubectl
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"

# Install
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

# Clean up
rm kubectl

# Verify
kubectl version --client
```

#### Step 4: Start Minikube

```bash
# Start with Docker driver
minikube start --driver=docker

# This will take 5-10 minutes on first run

# Verify
kubectl cluster-info
kubectl get nodes
```

#### Common WSL Minikube Issues

**Issue: "Docker driver not found"**
```bash
# Ensure Docker is running
sudo service docker status
sudo service docker start

# Try again
minikube start --driver=docker
```

**Issue: "Permission denied on Docker socket"**
```bash
# Add user to docker group
sudo usermod -aG docker $USER
newgrp docker

# Or run with sudo (not recommended)
sudo minikube start --driver=docker
```

**Issue: "Cannot connect to minikube"**
```bash
# Delete and recreate
minikube delete
minikube start --driver=docker
```

---

### WSL Quick Start Commands

```bash
# After setup, verify everything works:

# Check Docker
docker ps

# Check Kubernetes
kubectl cluster-info
kubectl get nodes

# If using Docker Desktop - should show docker-desktop
# If using Minikube - should show minikube

# Access from Windows PowerShell:
# kubectl commands work from both WSL and PowerShell if using Docker Desktop
```

---

## 📚 Additional Resources

### Docker Desktop
- Documentation: https://docs.docker.com/desktop/kubernetes/
- Enable Kubernetes: https://docs.docker.com/desktop/kubernetes/#enable-kubernetes
- WSL Integration: https://docs.docker.com/desktop/wsl/

### Minikube
- Documentation: https://minikube.sigs.k8s.io/docs/
- Start Guide: https://minikube.sigs.k8s.io/docs/start/
- Drivers: https://minikube.sigs.k8s.io/docs/drivers/

### Kubectl
- Install: https://kubernetes.io/docs/tasks/tools/
- Cheat Sheet: https://kubernetes.io/docs/reference/kubectl/cheatsheet/

### WSL
- WSL Documentation: https://docs.microsoft.com/en-us/windows/wsl/
- WSL + Docker: https://docs.docker.com/desktop/wsl/

---

## 🎓 Recommended Setup

**For WSL Users:** Docker Desktop with WSL 2 Integration (EASIEST)  
**For Windows Users:** Docker Desktop or Minikube  
**For Learning/Development:** Docker Desktop or Minikube  
**For Production Testing:** Cloud Kubernetes (GKE/EKS/AKS)  
**For Final Deployment:** Cloud Kubernetes with CI/CD

---

**After setting up your cluster, return to the main deployment guide and continue with the installation steps.**
