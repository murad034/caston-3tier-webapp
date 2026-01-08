# Phase 4: Quick Start Guide - Secret Management

**BMI & Health Tracker - Secret Creation**  
**Last Updated:** January 8, 2026

---

## 🚀 Quick Secret Creation

### Option 1: Using Automated Script (Recommended)

```bash
# In WSL/Linux
cd /mnt/e/Development/Server/laragon/www/devops/ostad-2025/caston_project/single-server-3tier-webapp

# Make script executable
chmod +x kubernetes/secrets/create-secrets.sh

# Run script
./kubernetes/secrets/create-secrets.sh
```

```powershell
# In PowerShell
cd E:\Development\Server\laragon\www\devops\ostad-2025\caston_project\single-server-3tier-webapp

# Run with Git Bash
bash kubernetes/secrets/create-secrets.sh
```

---

### Option 2: Manual Creation (Step-by-Step)

```bash
# Step 1: Create namespace (if not exists)
kubectl create namespace bmi-health-app

# Step 2: Create database credentials secret
kubectl create secret generic db-credentials \
  --from-literal=postgres-password='bmipass123' \
  --from-literal=database-url='postgresql://bmiuser:bmipass123@postgresql:5432/bmi_health_db' \
  --namespace=bmi-health-app

# Step 3: Create API keys secret
kubectl create secret generic api-keys \
  --from-literal=jwt-secret='your-jwt-secret-change-in-production' \
  --from-literal=session-secret='your-session-secret-change-in-production' \
  --from-literal=encryption-key='your-encryption-key-change-in-production' \
  --namespace=bmi-health-app

# Step 4: Verify secrets were created
kubectl get secrets -n bmi-health-app
```

---

## ✅ Verification

```bash
# List all secrets
kubectl get secrets -n bmi-health-app

# Expected output:
# NAME             TYPE     DATA   AGE
# db-credentials   Opaque   2      1m
# api-keys         Opaque   3      1m

# View secret details (without values)
kubectl describe secret db-credentials -n bmi-health-app

# Decode a secret value (for verification)
kubectl get secret db-credentials -n bmi-health-app \
  -o jsonpath='{.data.postgres-password}' | base64 -d
echo ""
```

---

## 🔄 Updating Secrets

```bash
# Update database password
kubectl create secret generic db-credentials \
  --from-literal=postgres-password='NEW_PASSWORD' \
  --from-literal=database-url='postgresql://bmiuser:NEW_PASSWORD@postgresql:5432/bmi_health_db' \
  --namespace=bmi-health-app \
  --dry-run=client -o yaml | kubectl apply -f -

# Restart pods to use new secrets
kubectl rollout restart deployment/backend -n bmi-health-app
kubectl rollout restart deployment/postgresql -n bmi-health-app
```

---

## 🛡️ Security Notes

1. **Change default passwords in production!**
2. **Never commit secrets to Git**
3. **Use strong random passwords:** `openssl rand -base64 32`
4. **Rotate secrets regularly** (every 90 days)
5. **Use external secret management in production** (Vault, AWS Secrets Manager)

---

## 🔧 Troubleshooting

### Secret not found
```bash
# Check if secret exists
kubectl get secret db-credentials -n bmi-health-app

# If not exists, create it
kubectl create secret generic db-credentials \
  --from-literal=postgres-password='bmipass123' \
  --namespace=bmi-health-app
```

### Pod can't access secret
```bash
# Check RBAC permissions
kubectl auth can-i get secrets \
  --as=system:serviceaccount:bmi-health-app:bmi-health-sa \
  -n bmi-health-app

# Apply RBAC if needed
kubectl apply -f kubernetes/rbac.yaml
```

### Secret value is empty
```bash
# Check encoding
kubectl get secret db-credentials -n bmi-health-app -o yaml

# Re-create with proper encoding
echo -n 'password' | base64  # Note: use -n to avoid newline
```

---

## 📚 See Full Documentation

For complete details, see [Secret_Management.md](../Secret_Management.md)

---

**Phase 4 Complete!** Secrets are ready for use in Phase 3 deployments.
