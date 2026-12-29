# poshspec.Kubernetes

A [poshspec](https://github.com/cdhunt/poshspec) plugin that tests Kubernetes resources, on Windows and Linux. It uses the official [.NET client library](https://github.com/kubernetes-client/csharp), so you do not need `kubectl`.

```powershell
Install-PSResource poshspec.Kubernetes
```

```powershell
Import-Module poshspec.Kubernetes

Describe 'Shop' {
    KubeNode node01 Ready -Be $true
    KubeDeployment web shop Ready -Be $true
    KubeDeployment web shop Images -Match 'busybox:1\.'
    KubePod db-0 shop RestartCount -BeLessThan 3
    KubeService web shop Ports -Be 80
    KubeSecret web-tls shop Keys -Match '^tls\.crt$'
    KubeConfigMap old-config shop -NotExist
}
```

## Syntax

```text
<Keyword> <Name> <Namespace> [<Property>] [operator] [-Context <name>] [-KubeConfig <path>] [-Because <reason>]
```

`KubeNamespace`, `KubeNode` and `KubePersistentVolume` are not in a namespace, so they do not have the `Namespace` parameter.

The [operators](https://github.com/cdhunt/poshspec/blob/main/docs/writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`. Without one, the test passes if the resource or property exists.

## Keywords

| Keyword | Properties |
|---|---|
| `KubeConfigMap` | `Keys`, `Data` |
| `KubeCronJob` | `Schedule`, `Suspended`, `LastScheduleTime`, `LastSuccessfulTime`, `Images` |
| `KubeDaemonSet` | `Ready`, `Replicas`, `ReadyReplicas`, `UpdatedReplicas`, `AvailableReplicas`, `Images` |
| `KubeDeployment` | `Ready`, `Replicas`, `ReadyReplicas`, `UpdatedReplicas`, `AvailableReplicas`, `Images` |
| `KubeIngress` | `ClassName`, `Hosts`, `TlsHosts`, `Address` |
| `KubeJob` | `Complete`, `Failed`, `Active`, `Succeeded`, `Images` |
| `KubeNamespace` | `Phase` |
| `KubeNode` | `Ready`, `Schedulable`, `KubeletVersion`, `OSImage`, `Architecture` |
| `KubePersistentVolume` | `Phase`, `Capacity`, `StorageClass`, `ReclaimPolicy`, `AccessModes` |
| `KubePersistentVolumeClaim` | `Phase`, `Capacity`, `StorageClass`, `VolumeName`, `AccessModes` |
| `KubePod` | `Phase`, `Ready`, `RestartCount`, `Images`, `NodeName`, `PodIP` |
| `KubeSecret` | `Type`, `Keys`, `Immutable` |
| `KubeService` | `Type`, `ClusterIP`, `Ports`, `Selector`, `Address` |
| `KubeServiceAccount` | |
| `KubeStatefulSet` | `Ready`, `Replicas`, `ReadyReplicas`, `UpdatedReplicas`, `Images` |

All keywords also have `Name`, `Namespace`, `Labels` and `Annotations`. For everything else, except in `KubeSecret`, use the path in the complete resource, as in the YAML:

```powershell
Describe 'Shop details' {
    KubeDeployment web shop Labels.app -Be web
    KubeDeployment web shop 'Annotations["example.com/owner"]' -Be team-shop
    KubeDeployment web shop Spec.Strategy.Type -Be RollingUpdate
    KubeConfigMap web-config shop 'Data["app.conf"]' -Match 'debug=false'
}
```

## Which cluster

The tests use the current context, like `kubectl`: from `$env:KUBECONFIG`, or else `~/.kube/config`. In a pod, they use its service account. Name the context to be sure that you test the right cluster. The test name shows it too.

```powershell
Describe 'Shop in staging' {
    KubeDeployment web shop Ready -Be $true -Context staging
}
```

## Notes

- `-NotExist` passes only if Kubernetes answers that the resource does not exist. It also passes if the namespace does not exist. It fails if the cluster cannot be reached, or if you may not read the resource.
- `Ready` of a deployment, stateful set or daemon set is only `$true` when a rollout is finished.
- `Images` has the images of all containers, except init containers. `-Be` and `-BeGreaterThan` must hold for all of them, and `-Match` for at least one.
- `Capacity` is in bytes: `-Be 10GB` in PowerShell is `10Gi` in Kubernetes.
- `KubeSecret` never returns the values of a secret, because a failing test would show them.

The client library and its dependencies are part of the module. See [THIRD-PARTY-NOTICES.txt](THIRD-PARTY-NOTICES.txt) for their licenses.
