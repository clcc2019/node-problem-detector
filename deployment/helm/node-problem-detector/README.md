# Node Problem Detector Helm Chart

这是一个用于部署Kubernetes Node Problem Detector的Helm Chart。Node Problem Detector是一个守护进程，运行在每个节点上，检测节点问题并将其报告给API服务器。

## 先决条件

- Kubernetes 1.16+
- Helm 3.0+

## 安装Chart

要安装名为`my-node-problem-detector`的release：

```bash
helm install my-node-problem-detector ./helm/node-problem-detector
```

该命令将在默认配置下部署Node Problem Detector到Kubernetes集群。[配置](#配置)部分列出了可以在安装期间配置的参数。

## 卸载Chart

要卸载/删除`my-node-problem-detector`部署：

```bash
helm uninstall my-node-problem-detector
```

该命令会删除与Chart关联的所有Kubernetes组件。

## 配置

下表列出了Node Problem Detector Chart的可配置参数及其默认值。

### 镜像配置

| 参数 | 描述 | 默认值 |
|------|------|--------|
| `image.repository` | Node Problem Detector镜像仓库 | `registry.k8s.io/node-problem-detector/node-problem-detector` |
| `image.tag` | Node Problem Detector镜像标签 | `""` (使用Chart.yaml中的appVersion) |
| `image.pullPolicy` | 镜像拉取策略 | `IfNotPresent` |
| `imagePullSecrets` | 镜像拉取密钥 | `[]` |

### 服务账户配置

| 参数 | 描述 | 默认值 |
|------|------|--------|
| `serviceAccount.create` | 是否创建服务账户 | `true` |
| `serviceAccount.annotations` | 服务账户注释 | `{}` |
| `serviceAccount.name` | 服务账户名称 | `""` |

### RBAC配置

| 参数 | 描述 | 默认值 |
|------|------|--------|
| `rbac.create` | 是否创建RBAC资源 | `true` |

### 资源配置

| 参数 | 描述 | 默认值 |
|------|------|--------|
| `resources.limits.cpu` | CPU限制 | `10m` |
| `resources.limits.memory` | 内存限制 | `80Mi` |
| `resources.requests.cpu` | CPU请求 | `10m` |
| `resources.requests.memory` | 内存请求 | `80Mi` |

### 调度配置

| 参数 | 描述 | 默认值 |
|------|------|--------|
| `nodeSelector` | 节点选择器 | `{}` |
| `tolerations` | 容忍度 | 见values.yaml |
| `affinity` | 亲和性 | 见values.yaml |

### 监视器配置

| 参数 | 描述 | 默认值 |
|------|------|--------|
| `monitors.systemLogMonitor.enabled` | 启用系统日志监视器 | `true` |
| `monitors.systemLogMonitor.configs` | 系统日志监视器配置文件列表 | `["kernel-monitor.json", "readonly-monitor.json", "docker-monitor.json"]` |
| `monitors.customPluginMonitor.enabled` | 启用自定义插件监视器 | `false` |
| `monitors.customPluginMonitor.configs` | 自定义插件监视器配置文件列表 | `[]` |
| `monitors.systemStatsMonitor.enabled` | 启用系统统计监视器 | `false` |
| `monitors.systemStatsMonitor.configs` | 系统统计监视器配置文件列表 | `[]` |

### 健康检查器配置

| 参数 | 描述 | 默认值 |
|------|------|--------|
| `healthChecker.enabled` | 启用健康检查器 | `false` |

### 其他配置

| 参数 | 描述 | 默认值 |
|------|------|--------|
| `namespace` | 部署命名空间 | `kube-system` |
| `nameOverride` | 名称覆盖 | `""` |
| `fullnameOverride` | 完整名称覆盖 | `""` |
| `podAnnotations` | Pod注释 | `{}` |
| `extraArgs` | 额外的命令行参数 | `[]` |
| `env` | 额外的环境变量 | `[]` |

## 使用示例

### 基本安装

```bash
helm install node-problem-detector ./helm/node-problem-detector
```

### 启用健康检查器

```bash
helm install node-problem-detector ./helm/node-problem-detector \
  --set healthChecker.enabled=true \
  --set monitors.customPluginMonitor.enabled=true \
  --set monitors.customPluginMonitor.configs[0]=health-checker-kubelet.json
```

### 自定义资源限制

```bash
helm install node-problem-detector ./helm/node-problem-detector \
  --set resources.limits.cpu=20m \
  --set resources.limits.memory=100Mi
```

### 使用自定义values文件

创建一个`custom-values.yaml`文件：

```yaml
resources:
  limits:
    cpu: 20m
    memory: 100Mi
  requests:
    cpu: 15m
    memory: 90Mi

healthChecker:
  enabled: true

monitors:
  customPluginMonitor:
    enabled: true
    configs:
      - health-checker-kubelet.json
```

然后安装：

```bash
helm install node-problem-detector ./helm/node-problem-detector -f custom-values.yaml
```

## 验证部署

安装后，可以通过以下命令验证部署：

```bash
# 检查DaemonSet状态
kubectl get daemonset -n kube-system node-problem-detector

# 检查Pod状态
kubectl get pods -n kube-system -l app.kubernetes.io/name=node-problem-detector

# 查看日志
kubectl logs -n kube-system -l app.kubernetes.io/name=node-problem-detector

# 检查节点条件
kubectl describe nodes | grep -A5 "Conditions:"
```

## 故障排除

### Pod无法启动

1. 检查镜像是否可用：
   ```bash
   kubectl describe pod -n kube-system -l app.kubernetes.io/name=node-problem-detector
   ```

2. 检查RBAC权限：
   ```bash
   kubectl get clusterrolebinding | grep node-problem-detector
   ```

### 配置问题

1. 检查ConfigMap：
   ```bash
   kubectl get configmap -n kube-system node-problem-detector-config -o yaml
   ```

2. 验证配置文件语法：
   ```bash
   kubectl logs -n kube-system -l app.kubernetes.io/name=node-problem-detector
   ```

## 贡献

欢迎贡献！请参阅[CONTRIBUTING.md](../../CONTRIBUTING.md)了解详细信息。

## 许可证

本项目采用Apache License 2.0许可证。详情请参阅[LICENSE](../../LICENSE)文件。
