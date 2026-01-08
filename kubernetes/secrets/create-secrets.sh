#!/bin/bash
# Secret Creation Script
# This script creates all necessary Kubernetes secrets for the BMI Health application

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== BMI Health Application - Secret Creation ===${NC}"
echo ""

# Namespace
NAMESPACE="bmi-health-app"

# Check if namespace exists
if ! kubectl get namespace $NAMESPACE &> /dev/null; then
    echo -e "${YELLOW}Creating namespace: $NAMESPACE${NC}"
    kubectl create namespace $NAMESPACE
fi

# Function to generate random password
generate_password() {
    openssl rand -base64 32 | tr -d "=+/" | cut -c1-25
}

# Function to encode base64
encode_base64() {
    echo -n "$1" | base64 | tr -d '\n'
}

echo -e "${GREEN}Step 1: Creating Database Credentials Secret${NC}"
echo "Enter PostgreSQL password (press Enter for auto-generated secure password):"
read -s DB_PASSWORD
if [ -z "$DB_PASSWORD" ]; then
    DB_PASSWORD=$(generate_password)
    echo -e "${YELLOW}Generated secure password: $DB_PASSWORD${NC}"
    echo -e "${RED}IMPORTANT: Save this password securely!${NC}"
fi

# Create database URL
DB_URL="postgresql://bmiuser:${DB_PASSWORD}@postgresql:5432/bmi_health_db"

# Create secret
kubectl create secret generic db-credentials \
  --from-literal=postgres-password="$DB_PASSWORD" \
  --from-literal=database-url="$DB_URL" \
  --namespace=$NAMESPACE \
  --dry-run=client -o yaml | kubectl apply -f -

echo -e "${GREEN}✓ Database credentials secret created${NC}"
echo ""

# ==========================================

echo -e "${GREEN}Step 2: Creating API Keys Secret${NC}"

# Generate JWT secret
echo "Generating JWT secret..."
JWT_SECRET=$(openssl rand -base64 32)

# Generate session secret
echo "Generating session secret..."
SESSION_SECRET=$(openssl rand -base64 32)

# Generate encryption key
echo "Generating encryption key..."
ENCRYPTION_KEY=$(openssl rand -base64 32)

# Create secret
kubectl create secret generic api-keys \
  --from-literal=jwt-secret="$JWT_SECRET" \
  --from-literal=session-secret="$SESSION_SECRET" \
  --from-literal=encryption-key="$ENCRYPTION_KEY" \
  --namespace=$NAMESPACE \
  --dry-run=client -o yaml | kubectl apply -f -

echo -e "${GREEN}✓ API keys secret created${NC}"
echo ""

# ==========================================

echo -e "${GREEN}Step 3: TLS Certificate (Optional)${NC}"
echo "Do you want to create a self-signed TLS certificate for testing? (y/n)"
read -r CREATE_TLS

if [ "$CREATE_TLS" = "y" ] || [ "$CREATE_TLS" = "Y" ]; then
    echo "Enter domain name (e.g., bmi-health.local):"
    read DOMAIN_NAME
    
    if [ -z "$DOMAIN_NAME" ]; then
        DOMAIN_NAME="bmi-health.local"
    fi
    
    echo "Generating self-signed certificate..."
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
      -keyout /tmp/tls.key \
      -out /tmp/tls.crt \
      -subj "/CN=${DOMAIN_NAME}/O=BMI Health App" 2>/dev/null
    
    kubectl create secret tls bmi-health-tls \
      --cert=/tmp/tls.crt \
      --key=/tmp/tls.key \
      --namespace=$NAMESPACE \
      --dry-run=client -o yaml | kubectl apply -f -
    
    # Cleanup
    rm /tmp/tls.key /tmp/tls.crt
    
    echo -e "${GREEN}✓ TLS certificate secret created${NC}"
    echo -e "${YELLOW}Note: This is a self-signed certificate for testing only!${NC}"
else
    echo -e "${YELLOW}Skipping TLS certificate creation${NC}"
    echo -e "${YELLOW}For production, use cert-manager with Let's Encrypt${NC}"
fi
echo ""

# ==========================================

echo -e "${GREEN}Step 4: Docker Registry Secret (Optional)${NC}"
echo "Do you want to create a Docker registry secret for private images? (y/n)"
read -r CREATE_DOCKER_SECRET

if [ "$CREATE_DOCKER_SECRET" = "y" ] || [ "$CREATE_DOCKER_SECRET" = "Y" ]; then
    echo "Enter Docker registry server (default: https://index.docker.io/v1/):"
    read DOCKER_SERVER
    if [ -z "$DOCKER_SERVER" ]; then
        DOCKER_SERVER="https://index.docker.io/v1/"
    fi
    
    echo "Enter Docker username:"
    read DOCKER_USERNAME
    
    echo "Enter Docker password:"
    read -s DOCKER_PASSWORD
    echo ""
    
    echo "Enter Docker email:"
    read DOCKER_EMAIL
    
    kubectl create secret docker-registry docker-registry-secret \
      --docker-server="$DOCKER_SERVER" \
      --docker-username="$DOCKER_USERNAME" \
      --docker-password="$DOCKER_PASSWORD" \
      --docker-email="$DOCKER_EMAIL" \
      --namespace=$NAMESPACE \
      --dry-run=client -o yaml | kubectl apply -f -
    
    echo -e "${GREEN}✓ Docker registry secret created${NC}"
else
    echo -e "${YELLOW}Skipping Docker registry secret creation${NC}"
fi
echo ""

# ==========================================

echo -e "${GREEN}=== Secret Creation Complete! ===${NC}"
echo ""
echo "Verify secrets:"
echo "  kubectl get secrets -n $NAMESPACE"
echo ""
echo "View secret details (without values):"
echo "  kubectl describe secret db-credentials -n $NAMESPACE"
echo ""
echo "Decode secret value:"
echo "  kubectl get secret db-credentials -n $NAMESPACE -o jsonpath='{.data.postgres-password}' | base64 -d"
echo ""
echo -e "${RED}IMPORTANT SECURITY NOTES:${NC}"
echo "1. Store all passwords and keys securely (password manager, vault)"
echo "2. Never commit secrets to Git repositories"
echo "3. Use .gitignore to exclude secret files"
echo "4. Rotate secrets regularly (every 90 days recommended)"
echo "5. Use RBAC to limit secret access"
echo "6. Consider using external secret management (Vault, AWS Secrets Manager)"
echo ""
echo -e "${GREEN}Next steps:${NC}"
echo "1. Deploy applications: kubectl apply -f kubernetes/"
echo "2. Verify pods are using secrets: kubectl get pods -n $NAMESPACE"
echo "3. Check logs for any secret-related issues"
echo ""
