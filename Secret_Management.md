# Secret Management - Complete Documentation

**Project:** BMI & Health Tracker  
**Phase:** 4 of 5  
**Status:** ✅ COMPLETED  
**Date:** January 8, 2026

---

## 📋 Table of Contents

- [Overview](#overview)
- [Secret Management Strategy](#secret-management-strategy)
- [Kubernetes Secrets Structure](#kubernetes-secrets-structure)
- [Creating Secrets](#creating-secrets)
- [Accessing Secrets](#accessing-secrets)
- [Updating Secrets](#updating-secrets)
- [Secret Rotation](#secret-rotation)
- [Security Best Practices](#security-best-practices)
- [Troubleshooting](#troubleshooting)
- [Production Recommendations](#production-recommendations)

---

## 🎯 Overview

Phase 4 focuses on securely managing sensitive information in the Kubernetes environment. This includes:

- **Database credentials** - PostgreSQL passwords and connection strings
- **API keys** - JWT secrets, session keys, encryption keys
- **TLS certificates** - HTTPS/SSL certificates for secure communication
- **Registry credentials** - Docker Hub or private registry authentication

**Why Secret Management Matters:**
- ✅ Prevents hardcoding secrets in application code
- ✅ Centralized secret management
- ✅ Easy secret rotation without code changes
- ✅ Access control via RBAC
- ✅ Encryption at rest (etcd encryption)

---

## 🔐 Secret Management Strategy

### Chosen Strategy: Kubernetes Native Secrets + External Secret Management (Hybrid)

We implement a **layered approach**:

#### Layer 1: Kubernetes Secrets (Development & Staging)
- Built-in Kubernetes secret management
- Base64 encoded (not encrypted)
- Stored in etcd
- Accessed via environment variables or volume mounts
- **Best for:** Development, testing, small deployments

#### Layer 2: External Secret Management (Production - Recommended)
- **HashiCorp Vault** - Dedicated secret management
- **AWS Secrets Manager** - Cloud-native AWS solution
- **Azure Key Vault** - Cloud-native Azure solution
- **Google Secret Manager** - Cloud-native GCP solution
- **Sealed Secrets** - GitOps-friendly encrypted secrets

---

### Why Hybrid Approach?

| Environment | Strategy | Reason |
|-------------|----------|--------|
| Development | Kubernetes Secrets | Simple, fast, no external dependencies |
| Staging | Kubernetes Secrets + Vault | Test secret management workflows |
| Production | External Secret Manager | Enhanced security, audit logs, compliance |

---

## 📦 Kubernetes Secrets Structure

### Directory Structure

```
kubernetes/
├── secrets/
│   ├── db-credentials.yaml       # Database passwords
│   ├── api-keys.yaml              # Application secrets
│   ├── tls-secret.yaml            # TLS certificates
│   ├── docker-registry-secret.yaml # Registry credentials
│   ├── create-secrets.sh          # Automated creation script
│   └── .gitignore                 # Prevent committing secrets
```

---

### Secret Types

#### 1. Opaque Secrets (Generic)
```yaml
apiVersion: v1
kind: Secret
metadata:
  name: db-credentials
  namespace: bmi-health-app
type: Opaque
data:
  postgres-password: Ym1pcGFzczEyMw==  # base64 encoded
  database-url: cG9zdGdyZXNxbDovLy4uLg==
```

**Use for:** Passwords, API keys, connection strings

---

#### 2. TLS Secrets
```yaml
apiVersion: v1
kind: Secret
metadata:
  name: bmi-health-tls
  namespace: bmi-health-app
type: kubernetes.io/tls
data:
  tls.crt: BASE64_ENCODED_CERTIFICATE
  tls.key: BASE64_ENCODED_PRIVATE_KEY
```

**Use for:** HTTPS certificates, mTLS

---

#### 3. Docker Registry Secrets
```yaml
apiVersion: v1
kind: Secret
metadata:
  name: docker-registry-secret
  namespace: bmi-health-app
type: kubernetes.io/dockerconfigjson
data:
  .dockerconfigjson: BASE64_ENCODED_DOCKER_CONFIG
```

**Use for:** Private Docker registry authentication

---

## 🔨 Creating Secrets

### Method 1: From Literal Values (Recommended)

```bash
# Database credentials
kubectl create secret generic db-credentials \
  --from-literal=postgres-password='YOUR_SECURE_PASSWORD' \
  --from-literal=database-url='postgresql://user:pass@host:5432/db' \
  --namespace=bmi-health-app

# API keys
kubectl create secret generic api-keys \
  --from-literal=jwt-secret='YOUR_JWT_SECRET' \
  --from-literal=session-secret='YOUR_SESSION_SECRET' \
  --from-literal=encryption-key='YOUR_ENCRYPTION_KEY' \
  --namespace=bmi-health-app
```

**Advantages:**
- No files to manage
- Secrets not written to disk
- Direct creation

---

### Method 2: From Files

```bash
# Create files with secrets
echo -n 'my-secure-password' > postgres-password.txt
echo -n 'my-jwt-secret' > jwt-secret.txt

# Create secret from files
kubectl create secret generic db-credentials \
  --from-file=postgres-password=postgres-password.txt \
  --namespace=bmi-health-app

# Clean up files
rm postgres-password.txt jwt-secret.txt
```

**Advantages:**
- Good for certificates
- Easier for complex values
- Can be scripted

---

### Method 3: From YAML Manifest

```bash
# Apply pre-configured YAML
kubectl apply -f kubernetes/secrets/db-credentials.yaml
kubectl apply -f kubernetes/secrets/api-keys.yaml
```

**Important:** Base64 encode values first:
```bash
echo -n 'my-password' | base64
# Output: bXktcGFzc3dvcmQ=
```

---

### Method 4: Automated Script (Recommended for Teams)

```bash
# Run the automated creation script
cd kubernetes/secrets
chmod +x create-secrets.sh
./create-secrets.sh
```

**Features:**
- Generates strong random passwords
- Creates all secrets at once
- Interactive prompts
- Validation

---

### Method 5: From Environment File

```bash
# Create .env file
cat > secrets.env << EOF
POSTGRES_PASSWORD=secure_password
JWT_SECRET=jwt_secret_key
SESSION_SECRET=session_secret_key
EOF

# Create secret from env file
kubectl create secret generic app-secrets \
  --from-env-file=secrets.env \
  --namespace=bmi-health-app

# Clean up
rm secrets.env
```

---

## 🔓 Accessing Secrets

### Method 1: Environment Variables (Recommended)

**In deployment YAML:**
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: backend
spec:
  template:
    spec:
      containers:
      - name: backend
        image: backend:latest
        env:
        # Single value from secret
        - name: DB_PASSWORD
          valueFrom:
            secretKeyRef:
              name: db-credentials
              key: postgres-password
        
        # Multiple values
        - name: DATABASE_URL
          valueFrom:
            secretKeyRef:
              name: db-credentials
              key: database-url
        
        - name: JWT_SECRET
          valueFrom:
            secretKeyRef:
              name: api-keys
              key: jwt-secret
```

**In application (Node.js):**
```javascript
// Access environment variables
const dbPassword = process.env.DB_PASSWORD;
const databaseUrl = process.env.DATABASE_URL;
const jwtSecret = process.env.JWT_SECRET;

// Use in application
const db = new Database(databaseUrl);
const jwt = require('jsonwebtoken');
const token = jwt.sign(payload, jwtSecret);
```

**Advantages:**
- Standard practice
- Works with all languages
- No file permissions issues
- Easy to use

---

### Method 2: Volume Mounts

**In deployment YAML:**
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: backend
spec:
  template:
    spec:
      containers:
      - name: backend
        image: backend:latest
        volumeMounts:
        - name: secret-volume
          mountPath: /etc/secrets
          readOnly: true
      
      volumes:
      - name: secret-volume
        secret:
          secretName: db-credentials
          items:
          - key: postgres-password
            path: db-password
          - key: database-url
            path: db-url
```

**In application (Node.js):**
```javascript
const fs = require('fs');

// Read secret from file
const dbPassword = fs.readFileSync('/etc/secrets/db-password', 'utf8');
const dbUrl = fs.readFileSync('/etc/secrets/db-url', 'utf8');
```

**Advantages:**
- Secrets as files
- Good for certificates
- Automatic updates (on pod restart)

---

### Method 3: All Environment Variables from Secret

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: backend
spec:
  template:
    spec:
      containers:
      - name: backend
        image: backend:latest
        envFrom:
        - secretRef:
            name: api-keys
```

**Result:** All keys in secret become environment variables

---

## 🔄 Updating Secrets

### Step 1: Update Secret Value

**Option A: Replace entire secret**
```bash
kubectl create secret generic db-credentials \
  --from-literal=postgres-password='NEW_PASSWORD' \
  --from-literal=database-url='NEW_URL' \
  --namespace=bmi-health-app \
  --dry-run=client -o yaml | kubectl apply -f -
```

**Option B: Edit secret directly**
```bash
kubectl edit secret db-credentials -n bmi-health-app
```

**Option C: Patch specific value**
```bash
# Encode new value
NEW_PASSWORD=$(echo -n 'new_password' | base64)

# Patch secret
kubectl patch secret db-credentials -n bmi-health-app \
  -p="{\"data\":{\"postgres-password\":\"$NEW_PASSWORD\"}}"
```

---

### Step 2: Restart Pods to Apply Changes

**Important:** Kubernetes doesn't automatically restart pods when secrets change

**Option A: Restart deployment**
```bash
kubectl rollout restart deployment/backend -n bmi-health-app
kubectl rollout restart deployment/frontend -n bmi-health-app
```

**Option B: Delete pods (will auto-recreate)**
```bash
kubectl delete pods -l app=backend -n bmi-health-app
```

**Option C: Use Reloader (automatic restart on secret change)**
```bash
# Install Reloader
kubectl apply -f https://raw.githubusercontent.com/stakater/Reloader/master/deployments/kubernetes/reloader.yaml

# Add annotation to deployment
annotations:
  secret.reloader.stakater.com/reload: "db-credentials"
```

---

## 🔁 Secret Rotation

### Rotation Strategy

**Recommended rotation schedule:**
- Database passwords: Every 90 days
- API keys: Every 180 days
- TLS certificates: Before expiry (Let's Encrypt: 90 days)
- Session secrets: Every 30 days

---

### Rotation Process

#### 1. Database Password Rotation

```bash
# Step 1: Generate new password
NEW_PASSWORD=$(openssl rand -base64 32)

# Step 2: Update PostgreSQL user password
kubectl exec -it deployment/postgresql -n bmi-health-app -- \
  psql -U postgres -c "ALTER USER bmiuser PASSWORD '$NEW_PASSWORD';"

# Step 3: Update Kubernetes secret
kubectl create secret generic db-credentials \
  --from-literal=postgres-password="$NEW_PASSWORD" \
  --from-literal=database-url="postgresql://bmiuser:$NEW_PASSWORD@postgresql:5432/bmi_health_db" \
  --namespace=bmi-health-app \
  --dry-run=client -o yaml | kubectl apply -f -

# Step 4: Restart application pods
kubectl rollout restart deployment/backend -n bmi-health-app

# Step 5: Verify connection
kubectl logs -n bmi-health-app -l app=backend --tail=20
```

---

#### 2. JWT Secret Rotation (Zero Downtime)

```bash
# Step 1: Generate new JWT secret
NEW_JWT_SECRET=$(openssl rand -base64 32)

# Step 2: Add new secret alongside old one
# Application should support multiple JWT secrets for validation
kubectl create secret generic api-keys-new \
  --from-literal=jwt-secret="$NEW_JWT_SECRET" \
  --namespace=bmi-health-app

# Step 3: Deploy application with both secrets
# Validate with new, accept both old and new

# Step 4: After grace period, remove old secret
# Step 5: Issue new tokens with new secret only
```

---

#### 3. TLS Certificate Rotation (with cert-manager)

```bash
# cert-manager automatically rotates Let's Encrypt certificates
# Manual check:
kubectl describe certificate bmi-health-tls -n bmi-health-app

# Force renewal:
kubectl delete certificate bmi-health-tls -n bmi-health-app
# cert-manager will recreate and renew
```

---

### Automation: Secret Rotation Script

```bash
#!/bin/bash
# rotate-secrets.sh

# Rotate database password
rotate_db_password() {
    echo "Rotating database password..."
    NEW_PASS=$(openssl rand -base64 32)
    
    # Update database
    kubectl exec deployment/postgresql -n bmi-health-app -- \
      psql -U postgres -c "ALTER USER bmiuser PASSWORD '$NEW_PASS';"
    
    # Update secret
    kubectl create secret generic db-credentials \
      --from-literal=postgres-password="$NEW_PASS" \
      --namespace=bmi-health-app \
      --dry-run=client -o yaml | kubectl apply -f -
    
    # Restart pods
    kubectl rollout restart deployment/backend -n bmi-health-app
    
    echo "Database password rotated successfully"
}

# Schedule with cron:
# 0 0 1 */3 * /path/to/rotate-secrets.sh  # Every 3 months
```

---

## 🛡️ Security Best Practices

### 1. Never Commit Secrets to Git

**.gitignore:**
```
# Secrets
kubernetes/secrets/*.yaml
!kubernetes/secrets/.gitkeep
*.env
*secrets*
*password*
*.key
*.crt
*.pem
```

---

### 2. Use Strong Random Values

```bash
# Generate strong passwords
openssl rand -base64 32

# Generate UUID
uuidgen

# Generate hex string
openssl rand -hex 32
```

---

### 3. Enable etcd Encryption at Rest

**EncryptionConfiguration:**
```yaml
apiVersion: apiserver.config.k8s.io/v1
kind: EncryptionConfiguration
resources:
  - resources:
    - secrets
    providers:
    - aescbc:
        keys:
        - name: key1
          secret: <BASE64_ENCODED_SECRET>
    - identity: {}
```

**Apply to kube-apiserver:**
```bash
--encryption-provider-config=/path/to/encryption-config.yaml
```

---

### 4. RBAC for Secret Access

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: secret-reader
  namespace: bmi-health-app
rules:
- apiGroups: [""]
  resources: ["secrets"]
  verbs: ["get", "list"]
  resourceNames: ["db-credentials", "api-keys"]  # Specific secrets only

---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: read-secrets
  namespace: bmi-health-app
subjects:
- kind: ServiceAccount
  name: bmi-health-sa
  namespace: bmi-health-app
roleRef:
  kind: Role
  name: secret-reader
  apiGroup: rbac.authorization.k8s.io
```

---

### 5. Audit Secret Access

```yaml
# Enable audit logging
apiVersion: audit.k8s.io/v1
kind: Policy
rules:
- level: RequestResponse
  resources:
  - group: ""
    resources: ["secrets"]
  verbs: ["get", "list", "watch"]
```

---

### 6. Use External Secret Management (Production)

#### Option A: HashiCorp Vault

```bash
# Install Vault
helm install vault hashicorp/vault

# Store secret in Vault
vault kv put secret/bmi-health/db password="secure_password"

# Use External Secrets Operator
apiVersion: external-secrets.io/v1beta1
kind: ExternalSecret
metadata:
  name: db-credentials
spec:
  secretStoreRef:
    name: vault-backend
  target:
    name: db-credentials
  data:
  - secretKey: postgres-password
    remoteRef:
      key: secret/bmi-health/db
      property: password
```

---

#### Option B: AWS Secrets Manager

```bash
# Store in AWS Secrets Manager
aws secretsmanager create-secret \
  --name bmi-health/db-credentials \
  --secret-string '{"password":"secure_password"}'

# Use External Secrets Operator
apiVersion: external-secrets.io/v1beta1
kind: ExternalSecret
metadata:
  name: db-credentials
spec:
  secretStoreRef:
    name: aws-secrets-manager
  target:
    name: db-credentials
  data:
  - secretKey: postgres-password
    remoteRef:
      key: bmi-health/db-credentials
      property: password
```

---

#### Option C: Sealed Secrets (GitOps)

```bash
# Install Sealed Secrets controller
kubectl apply -f https://github.com/bitnami-labs/sealed-secrets/releases/download/v0.24.0/controller.yaml

# Create sealed secret
kubectl create secret generic db-credentials \
  --from-literal=password=my-secret \
  --dry-run=client -o yaml | \
  kubeseal -o yaml > sealed-secret.yaml

# Commit sealed-secret.yaml to Git (safe!)
git add sealed-secret.yaml
git commit -m "Add database credentials (sealed)"
```

---

### 7. Principle of Least Privilege

- Only grant secret access to pods that need it
- Use separate secrets for different components
- Limit secret scope to specific keys
- Use ServiceAccounts with specific RBAC

---

### 8. Regular Security Audits

```bash
# List all secrets
kubectl get secrets --all-namespaces

# Check secret usage
kubectl get pods -n bmi-health-app -o json | \
  jq '.items[].spec.containers[].env[] | select(.valueFrom.secretKeyRef)'

# Audit RBAC for secrets
kubectl get rolebindings -n bmi-health-app -o json | \
  jq '.items[] | select(.roleRef.name | contains("secret"))'
```

---

## 🔧 Troubleshooting

### Issue 1: Pod Can't Access Secret

**Symptoms:**
- Pod crashes with "secret not found"
- Environment variable is empty

**Solutions:**
```bash
# Check secret exists
kubectl get secret db-credentials -n bmi-health-app

# Check secret has correct keys
kubectl describe secret db-credentials -n bmi-health-app

# Check pod has correct secret reference
kubectl get pod <pod-name> -n bmi-health-app -o yaml | grep -A 10 secretKeyRef

# Check RBAC permissions
kubectl auth can-i get secrets --as=system:serviceaccount:bmi-health-app:bmi-health-sa -n bmi-health-app
```

---

### Issue 2: Secret Value is Empty

**Cause:** Base64 encoding issue

**Solution:**
```bash
# Check encoded value
kubectl get secret db-credentials -n bmi-health-app -o yaml

# Decode value
kubectl get secret db-credentials -n bmi-health-app -o jsonpath='{.data.postgres-password}' | base64 -d

# Re-encode properly
echo -n 'my-password' | base64
# Note: Use -n to avoid newline
```

---

### Issue 3: Secret Update Not Reflected in Pod

**Cause:** Pods don't auto-restart on secret changes

**Solution:**
```bash
# Option 1: Restart deployment
kubectl rollout restart deployment/backend -n bmi-health-app

# Option 2: Delete pods
kubectl delete pods -l app=backend -n bmi-health-app

# Option 3: Install Reloader for automatic restarts
```

---

### Issue 4: Permission Denied

**Cause:** RBAC restrictions

**Solution:**
```bash
# Check ServiceAccount
kubectl get serviceaccount bmi-health-sa -n bmi-health-app

# Check Role
kubectl get role -n bmi-health-app

# Check RoleBinding
kubectl get rolebinding -n bmi-health-app

# Create proper RBAC
kubectl apply -f kubernetes/rbac.yaml
```

---

## 🚀 Production Recommendations

### 1. Use External Secret Management

**Recommended Solutions:**

| Cloud Provider | Solution | Why |
|---------------|----------|-----|
| AWS | AWS Secrets Manager + External Secrets Operator | Native integration, automatic rotation |
| Azure | Azure Key Vault + CSI Driver | Native integration, HSM support |
| GCP | Google Secret Manager + External Secrets Operator | Native integration, versioning |
| Multi-cloud | HashiCorp Vault | Cloud-agnostic, advanced features |
| On-premise | HashiCorp Vault | Self-hosted, enterprise features |

---

### 2. Implement Secret Rotation

```yaml
# Rotation schedule
Database Passwords:  Every 90 days
API Keys:           Every 180 days
TLS Certificates:   Before expiry (auto with cert-manager)
Service Accounts:   Every 365 days
```

---

### 3. Enable Encryption at Rest

- Enable etcd encryption
- Use cloud provider's encryption
- Encrypt backups

---

### 4. Audit and Monitor

- Enable Kubernetes audit logs
- Monitor secret access patterns
- Alert on suspicious activity
- Regular security reviews

---

### 5. Disaster Recovery

```bash
# Backup secrets (encrypted)
kubectl get secrets -n bmi-health-app -o yaml > secrets-backup.yaml
# Encrypt this file before storing!

# Restore secrets
kubectl apply -f secrets-backup.yaml
```

---

## 📊 Phase 4 Completion Checklist

- [x] Database credentials secret created
- [x] API keys secret created
- [x] TLS certificate secret template created
- [x] Docker registry secret template created
- [x] Secret creation script provided
- [x] Documentation complete
- [x] Security best practices documented
- [x] Rotation strategy defined
- [x] Troubleshooting guide included
- [x] Production recommendations provided

---

## 🎯 Quick Reference Commands

```bash
# Create secret
kubectl create secret generic my-secret \
  --from-literal=key=value \
  --namespace=bmi-health-app

# View secrets (list)
kubectl get secrets -n bmi-health-app

# View secret details
kubectl describe secret db-credentials -n bmi-health-app

# Get secret value (decoded)
kubectl get secret db-credentials -n bmi-health-app \
  -o jsonpath='{.data.postgres-password}' | base64 -d

# Update secret
kubectl create secret generic db-credentials \
  --from-literal=postgres-password='NEW_VALUE' \
  --namespace=bmi-health-app \
  --dry-run=client -o yaml | kubectl apply -f -

# Delete secret
kubectl delete secret db-credentials -n bmi-health-app

# Restart pods after secret update
kubectl rollout restart deployment/backend -n bmi-health-app
```

---

## 📚 Additional Resources

### Documentation
- [Kubernetes Secrets](https://kubernetes.io/docs/concepts/configuration/secret/)
- [External Secrets Operator](https://external-secrets.io/)
- [Sealed Secrets](https://github.com/bitnami-labs/sealed-secrets)
- [HashiCorp Vault](https://www.vaultproject.io/)

### Best Practices
- [OWASP Secrets Management](https://owasp.org/www-community/vulnerabilities/Use_of_hard-coded_password)
- [CIS Kubernetes Benchmark - Secrets](https://www.cisecurity.org/benchmark/kubernetes)
- [Secret Store CSI Driver](https://secrets-store-csi-driver.sigs.k8s.io/)

---

## 📝 Summary

**Phase 4 Status:** ✅ **COMPLETE**

**Deliverables:**
- ✅ Kubernetes secret manifests (4 files)
- ✅ Automated secret creation script
- ✅ Complete documentation
- ✅ Security best practices
- ✅ Rotation strategy
- ✅ Troubleshooting guide

**Secret Types Implemented:**
- ✅ Database credentials (Opaque)
- ✅ API keys (Opaque)
- ✅ TLS certificates (kubernetes.io/tls)
- ✅ Docker registry (kubernetes.io/dockerconfigjson)

**Ready for:**
- ✅ Production deployment with secure secrets
- ✅ Phase 5: Monitoring (Prometheus, Loki, Grafana)

---

**Phase 4 Complete!** Ready to proceed to Phase 5: Monitoring Tools 🚀

**Last Updated:** January 8, 2026  
**Status:** ✅ COMPLETE
