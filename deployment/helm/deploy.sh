#!/bin/bash

# Node Problem Detector Helm Deployment Script
# Usage: ./deploy.sh [install|upgrade|uninstall] [release-name] [options]

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHART_DIR="${SCRIPT_DIR}/node-problem-detector"
RELEASE_NAME="${2:-node-problem-detector}"
NAMESPACE="${NAMESPACE:-kube-system}"

# Color output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Print colored messages
print_message() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
}

# Check if Helm is installed
check_helm() {
    if ! command -v helm &> /dev/null; then
        print_message $RED "Error: Helm is not installed. Please install Helm first."
        exit 1
    fi
}

# Check Kubernetes connection
check_kubernetes() {
    if ! kubectl cluster-info &> /dev/null; then
        print_message $RED "Error: Cannot connect to Kubernetes cluster. Please check kubeconfig."
        exit 1
    fi
}

# Show help information
show_help() {
    cat << EOF
Node Problem Detector Helm Deployment Script

Usage:
    $0 install [release-name] [options]     # Install Node Problem Detector
    $0 upgrade [release-name] [options]     # Upgrade Node Problem Detector
    $0 uninstall [release-name]             # Uninstall Node Problem Detector
    $0 status [release-name]                # View deployment status
    $0 lint                                 # Validate Chart syntax
    $0 template [release-name] [options]    # Generate Kubernetes resource templates

Options:
    -f, --values FILE                       # Specify values file
    -n, --namespace NAMESPACE               # Specify namespace (default: kube-system)
    --set KEY=VALUE                         # Set values
    --dry-run                               # Simulate run
    --debug                                 # Enable debug mode
    -h, --help                              # Show help information

Examples:
    # Basic installation
    $0 install

    # Install with custom release name
    $0 install my-npd

    # Enable health checker
    $0 install npd -f examples/values-with-healthchecker.yaml

    # Set custom resource limits
    $0 install npd --set resources.limits.cpu=20m --set resources.limits.memory=100Mi

    # Upgrade deployment
    $0 upgrade npd

    # View status
    $0 status npd

    # Uninstall
    $0 uninstall npd

Environment Variables:
    NAMESPACE                               # Deployment namespace (default: kube-system)

EOF
}

# Install or upgrade
install_or_upgrade() {
    local action=$1
    shift
    local extra_args=()
    
    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -f|--values)
                extra_args+=("$1" "$2")
                shift 2
                ;;
            -n|--namespace)
                NAMESPACE="$2"
                shift 2
                ;;
            --set)
                extra_args+=("$1" "$2")
                shift 2
                ;;
            --dry-run)
                extra_args+=("$1")
                shift
                ;;
            --debug)
                extra_args+=("$1")
                shift
                ;;
            *)
                extra_args+=("$1")
                shift
                ;;
        esac
    done

    print_message $YELLOW "${action^}ing Node Problem Detector..."
    print_message $YELLOW "Release name: ${RELEASE_NAME}"
    print_message $YELLOW "Namespace: ${NAMESPACE}"
    
    helm $action $RELEASE_NAME $CHART_DIR \
        --namespace $NAMESPACE \
        --create-namespace \
        "${extra_args[@]}"
    
    if [[ "${extra_args[*]}" != *"--dry-run"* ]]; then
        print_message $GREEN "${action^} completed successfully!"
        print_message $YELLOW "Check deployment status:"
        kubectl get daemonset -n $NAMESPACE $RELEASE_NAME
    fi
}

# Uninstall
uninstall() {
    print_message $YELLOW "Uninstalling Node Problem Detector..."
    print_message $YELLOW "Release name: ${RELEASE_NAME}"
    print_message $YELLOW "Namespace: ${NAMESPACE}"
    
    helm uninstall $RELEASE_NAME --namespace $NAMESPACE
    print_message $GREEN "Uninstall completed successfully!"
}

# View status
status() {
    print_message $YELLOW "Node Problem Detector Status:"
    print_message $YELLOW "Release name: ${RELEASE_NAME}"
    print_message $YELLOW "Namespace: ${NAMESPACE}"
    
    echo
    print_message $YELLOW "Helm Release Status:"
    helm status $RELEASE_NAME --namespace $NAMESPACE
    
    echo
    print_message $YELLOW "DaemonSet Status:"
    kubectl get daemonset -n $NAMESPACE $RELEASE_NAME
    
    echo
    print_message $YELLOW "Pod Status:"
    kubectl get pods -n $NAMESPACE -l app.kubernetes.io/name=node-problem-detector
}

# Validate Chart
lint() {
    print_message $YELLOW "Validating Helm Chart..."
    helm lint $CHART_DIR
    print_message $GREEN "Chart validation passed!"
}

# Generate templates
template() {
    local template_release_name="${1:-$RELEASE_NAME}"
    shift || true
    local extra_args=()
    
    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -f|--values)
                extra_args+=("$1" "$2")
                shift 2
                ;;
            -n|--namespace)
                NAMESPACE="$2"
                shift 2
                ;;
            --set)
                extra_args+=("$1" "$2")
                shift 2
                ;;
            --debug)
                extra_args+=("$1")
                shift
                ;;
            *)
                extra_args+=("$1")
                shift
                ;;
        esac
    done

    print_message $YELLOW "Generating Kubernetes resource templates..."
    helm template $template_release_name $CHART_DIR \
        --namespace $NAMESPACE \
        "${extra_args[@]}"
}

# Main function
main() {
    check_helm
    check_kubernetes
    
    case "${1:-help}" in
        install)
            shift
            install_or_upgrade install "$@"
            ;;
        upgrade)
            shift
            install_or_upgrade upgrade "$@"
            ;;
        uninstall)
            uninstall
            ;;
        status)
            status
            ;;
        lint)
            lint
            ;;
        template)
            shift
            template "$@"
            ;;
        help|-h|--help)
            show_help
            ;;
        *)
            print_message $RED "Error: Unknown command '$1'"
            echo
            show_help
            exit 1
            ;;
    esac
}

main "$@"
