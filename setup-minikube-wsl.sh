#!/bin/bash
# Minikube Setup Script for WSL
# Run this in your WSL terminal

set -e

echo "=== Minikube Installation for WSL ==="
echo ""

# Step 1: Install Docker in WSL
echo "Step 1: Installing Docker..."
sudo apt-get update
sudo apt-get install -y docker.io

# Start Docker
echo "Starting Docker service..."
sudo service docker start

# Add user to docker group
echo "Adding user to docker group..."
sudo usermod -aG docker $USER

# Step 2: Install kubectl
echo ""
echo "Step 2: Installing kubectl..."
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
rm kubectl

# Step 3: Install Minikube
echo ""
echo "Step 3: Installing Minikube..."
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube
rm minikube-linux-amd64

# Step 4: Start Minikube
echo ""
echo "Step 4: Starting Minikube..."
echo "This will take 5-10 minutes on first run..."
minikube start --driver=docker

# Step 5: Verify installation
echo ""
echo "Step 5: Verifying installation..."
kubectl cluster-info
kubectl get nodes

echo ""
echo "=== Installation Complete! ==="
echo ""
echo "Your Kubernetes cluster is ready!"
echo "Run 'kubectl get nodes' to verify."
echo ""
echo "NOTE: You may need to log out and log back in for docker group changes to take effect."
echo "Or run: newgrp docker"
