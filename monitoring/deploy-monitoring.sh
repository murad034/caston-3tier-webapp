#!/bin/bash

###############################################################################
# Monitoring Stack Deployment Script
# Deploys Prometheus, Loki, Promtail, and Grafana to Kubernetes
###############################################################################

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_header() {
    echo ""
    echo "============================================================"
    echo "$1"
    echo "============================================================"
    echo ""
}

# Check prerequisites
check_prerequisites() {
    print_header "Checking Prerequisites"
    
    # Check kubectl
    if ! command -v kubectl &> /dev/null; then
        print_error "kubectl not found. Please install kubectl."
        exit 1
    fi
    print_success "kubectl is installed"
    
    # Check cluster connection
    if ! kubectl cluster-info &> /dev/null; then
        print_error "Cannot connect to Kubernetes cluster. Is your cluster running?"
        exit 1
    fi
    print_success "Connected to Kubernetes cluster"
    
    # Display cluster info
    print_info "Cluster info:"
    kubectl cluster-info | head -n 1
}

# Deploy namespace
deploy_namespace() {
    print_header "Deploying Monitoring Namespace"
    
    if kubectl get namespace monitoring &> /dev/null; then
        print_warning "Namespace 'monitoring' already exists"
    else
        kubectl apply -f namespace.yaml
        print_success "Namespace created"
    fi
}

# Deploy Prometheus
deploy_prometheus() {
    print_header "Deploying Prometheus"
    
    print_info "Applying Prometheus RBAC..."
    kubectl apply -f prometheus-rbac.yaml
    
    print_info "Applying Prometheus configuration..."
    kubectl apply -f prometheus-config.yaml
    
    print_info "Deploying Prometheus..."
    kubectl apply -f prometheus-deployment.yaml
    
    print_info "Waiting for Prometheus to be ready..."
    kubectl wait --for=condition=ready pod -l app=prometheus -n monitoring --timeout=300s
    
    print_success "Prometheus deployed successfully"
}

# Deploy Loki
deploy_loki() {
    print_header "Deploying Loki"
    
    print_info "Applying Loki configuration..."
    kubectl apply -f loki-config.yaml
    
    print_info "Deploying Loki..."
    kubectl apply -f loki-deployment.yaml
    
    print_info "Waiting for Loki to be ready..."
    kubectl wait --for=condition=ready pod -l app=loki -n monitoring --timeout=300s
    
    print_success "Loki deployed successfully"
}

# Deploy Promtail
deploy_promtail() {
    print_header "Deploying Promtail"
    
    print_info "Applying Promtail configuration..."
    kubectl apply -f promtail-config.yaml
    
    print_info "Deploying Promtail DaemonSet..."
    kubectl apply -f promtail-daemonset.yaml
    
    print_info "Waiting for Promtail to be ready..."
    sleep 10  # Give DaemonSet time to start
    
    print_success "Promtail deployed successfully"
}

# Deploy Grafana
deploy_grafana() {
    print_header "Deploying Grafana"
    
    print_info "Applying Grafana data sources..."
    kubectl apply -f grafana-datasources.yaml
    
    print_info "Deploying Grafana..."
    kubectl apply -f grafana-deployment.yaml
    
    print_info "Waiting for Grafana to be ready..."
    kubectl wait --for=condition=ready pod -l app=grafana -n monitoring --timeout=300s
    
    print_success "Grafana deployed successfully"
}

# Verify deployment
verify_deployment() {
    print_header "Verifying Deployment"
    
    print_info "Checking pods status:"
    kubectl get pods -n monitoring
    
    echo ""
    print_info "Checking services:"
    kubectl get svc -n monitoring
    
    echo ""
    print_info "Checking endpoints:"
    kubectl get endpoints -n monitoring
}

# Display access instructions
show_access_info() {
    print_header "Access Information"
    
    echo "Monitoring stack deployed successfully!"
    echo ""
    echo "To access the monitoring tools:"
    echo ""
    echo "1. Prometheus:"
    echo "   kubectl port-forward -n monitoring svc/prometheus 9090:9090"
    echo "   Then visit: http://localhost:9090"
    echo ""
    echo "2. Loki:"
    echo "   kubectl port-forward -n monitoring svc/loki 3100:3100"
    echo "   Then visit: http://localhost:3100/ready"
    echo ""
    echo "3. Grafana:"
    echo "   kubectl port-forward -n monitoring svc/grafana 3000:3000"
    echo "   Then visit: http://localhost:3000"
    echo "   Login: admin / admin"
    echo ""
    echo "Or use NodePort (if using Minikube/Docker Desktop):"
    echo "   Grafana: http://localhost:30000"
    echo ""
    print_success "Deployment complete! 🎉"
}

# Cleanup function
cleanup() {
    print_header "Cleaning Up Monitoring Stack"
    
    read -p "Are you sure you want to delete the monitoring namespace? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_info "Deleting monitoring namespace..."
        kubectl delete namespace monitoring
        print_success "Monitoring stack removed"
    else
        print_info "Cleanup cancelled"
    fi
}

# Main menu
show_menu() {
    echo ""
    echo "============================================================"
    echo "   Monitoring Stack Deployment Script"
    echo "============================================================"
    echo "1. Deploy full monitoring stack (Prometheus, Loki, Grafana)"
    echo "2. Deploy Prometheus only"
    echo "3. Deploy Loki only"
    echo "4. Deploy Grafana only"
    echo "5. Verify deployment"
    echo "6. Show access information"
    echo "7. Cleanup (delete monitoring namespace)"
    echo "8. Exit"
    echo "============================================================"
    echo ""
}

# Main script
main() {
    if [[ "$1" == "--auto" ]]; then
        # Automated deployment
        check_prerequisites
        deploy_namespace
        deploy_prometheus
        deploy_loki
        deploy_promtail
        deploy_grafana
        verify_deployment
        show_access_info
        exit 0
    fi
    
    # Interactive mode
    while true; do
        show_menu
        read -p "Select an option (1-8): " choice
        
        case $choice in
            1)
                check_prerequisites
                deploy_namespace
                deploy_prometheus
                deploy_loki
                deploy_promtail
                deploy_grafana
                verify_deployment
                show_access_info
                ;;
            2)
                check_prerequisites
                deploy_namespace
                deploy_prometheus
                ;;
            3)
                check_prerequisites
                deploy_namespace
                deploy_loki
                deploy_promtail
                ;;
            4)
                check_prerequisites
                deploy_namespace
                deploy_grafana
                ;;
            5)
                verify_deployment
                ;;
            6)
                show_access_info
                ;;
            7)
                cleanup
                ;;
            8)
                print_info "Exiting..."
                exit 0
                ;;
            *)
                print_error "Invalid option. Please select 1-8."
                ;;
        esac
        
        echo ""
        read -p "Press Enter to continue..."
    done
}

# Run main function
main "$@"
