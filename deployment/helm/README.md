# Node Problem Detector Helm Deployment

This directory contains the Helm Chart and related tools for deploying Kubernetes Node Problem Detector.

## Directory Structure

```
deployment/helm/
├── README.md                           # This file
├── deploy.sh                           # Deployment script
├── node-problem-detector/              # Helm Chart directory
│   ├── Chart.yaml                      # Chart metadata
│   ├── values.yaml                     # Default configuration values
│   ├── README.md                       # Chart documentation
│   ├── .helmignore                     # Helm ignore file
│   ├── templates/                      # Kubernetes resource templates
│   │   ├── _helpers.tpl                # Template helper functions
│   │   ├── serviceaccount.yaml         # Service account
│   │   ├── rbac.yaml                   # RBAC permissions
│   │   ├── configmap.yaml              # Configuration map
│   │   ├── daemonset.yaml              # DaemonSet deployment
│   │   └── NOTES.txt                   # Post-deployment notes
│   └── examples/                       # Example configuration files
│       └── values-with-healthchecker.yaml
└── node-problem-detector-0.1.0.tgz    # Packaged Chart file
```

## Quick Start

### 1. Using the Deployment Script (Recommended)

The easiest way is to use the provided deployment script:

```bash
# Basic installation
./deployment/helm/deploy.sh install

# View help
./deployment/helm/deploy.sh help
```

### 2. Direct Helm Commands

```bash
# Install
helm install node-problem-detector ./deployment/helm/node-problem-detector

# Upgrade
helm upgrade node-problem-detector ./deployment/helm/node-problem-detector

# Uninstall
helm uninstall node-problem-detector
```

## Deployment Options

### Basic Deployment

```bash
# Deploy with default configuration
./deployment/helm/deploy.sh install npd

# Or using Helm command
helm install npd ./deployment/helm/node-problem-detector
```

### Enable Health Checker

```bash
# Using example configuration file
./deployment/helm/deploy.sh install npd -f ./deployment/helm/node-problem-detector/examples/values-with-healthchecker.yaml

# Or via command line parameters
./deployment/helm/deploy.sh install npd \
  --set healthChecker.enabled=true \
  --set monitors.customPluginMonitor.enabled=true
```

### Custom Resource Configuration

```bash
# Adjust resource limits
./deployment/helm/deploy.sh install npd \
  --set resources.limits.cpu=20m \
  --set resources.limits.memory=100Mi \
  --set resources.requests.cpu=15m \
  --set resources.requests.memory=90Mi
```

### Custom Namespace

```bash
# Deploy to custom namespace
./deployment/helm/deploy.sh install npd -n monitoring

# Or set environment variable
export NAMESPACE=monitoring
./deployment/helm/deploy.sh install npd
```

## Verify Deployment

### Check Deployment Status

```bash
# Using deployment script
./deployment/helm/deploy.sh status npd

# Or using kubectl commands
kubectl get daemonset -n kube-system npd
kubectl get pods -n kube-system -l app.kubernetes.io/name=node-problem-detector
```

### View Logs

```bash
kubectl logs -n kube-system -l app.kubernetes.io/name=node-problem-detector
```

### Check Node Conditions

```bash
kubectl describe nodes | grep -A5 "Conditions:"
```

### View Events

```bash
kubectl get events --field-selector involvedObject.kind=Node
```

## Configuration Options

For detailed configuration options, please refer to the [Chart documentation](node-problem-detector/README.md).

Main configuration categories:

- **Image Configuration**: Image repository, tag, pull policy
- **Monitor Configuration**: System log, custom plugin, system stats monitors
- **Resource Configuration**: CPU and memory limits/requests
- **Scheduling Configuration**: Node selector, tolerations, affinity
- **Security Configuration**: Service account, RBAC permissions
- **Health Checker**: Additional health check functionality

## Troubleshooting

### Common Issues

1. **Pods fail to start**
   ```bash
   kubectl describe pod -n kube-system -l app.kubernetes.io/name=node-problem-detector
   ```

2. **Permission issues**
   ```bash
   kubectl get clusterrolebinding | grep node-problem-detector
   ```

3. **Configuration issues**
   ```bash
   kubectl get configmap -n kube-system -o yaml
   ```

### Debug Mode

```bash
# Enable debug mode
./deployment/helm/deploy.sh install npd --debug

# Dry run (simulate without actual deployment)
./deployment/helm/deploy.sh install npd --dry-run
```

## Development and Testing

### Validate Chart Syntax

```bash
./deployment/helm/deploy.sh lint
```

### Generate Templates

```bash
./deployment/helm/deploy.sh template test-release
```

### Package Chart

```bash
helm package ./deployment/helm/node-problem-detector
```

## Upgrade and Maintenance

### Upgrade Deployment

```bash
# Upgrade to new version
./deployment/helm/deploy.sh upgrade npd

# Upgrade with new configuration file
./deployment/helm/deploy.sh upgrade npd -f new-values.yaml
```

### Rollback Deployment

```bash
# View history
helm history npd -n kube-system

# Rollback to previous version
helm rollback npd -n kube-system

# Rollback to specific version
helm rollback npd 1 -n kube-system
```

## Uninstall

```bash
# Using deployment script
./deployment/helm/deploy.sh uninstall npd

# Or using Helm command
helm uninstall npd -n kube-system
```

## Contributing

If you find issues or have improvement suggestions, please:

1. Check existing [Issues](https://github.com/kubernetes/node-problem-detector/issues)
2. Create a new Issue describing the problem
3. Submit a Pull Request

## License

This project is licensed under the Apache License 2.0. See the [LICENSE](../../LICENSE) file for details.
