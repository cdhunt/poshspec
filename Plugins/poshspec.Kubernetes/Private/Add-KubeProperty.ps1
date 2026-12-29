# Adds short names for the most used properties. The complete resource stays available in Metadata, Spec and Status.
function Add-KubeProperty([string]$Kind, [object]$Resource) {
    $metadata = $Resource.Metadata; $spec = $Resource.Spec; $status = $Resource.Status
    $condition = { param($Type) ($status.Conditions | Where-Object Type -EQ $Type).Status -eq 'True' }
    # Kubernetes leaves out a count of 0.
    $count = { param($Value) [int]($Value ?? 0) }
    # False while a change has not been seen by the cluster yet, because the counts are old then.
    $observed = $status.ObservedGeneration -ge $metadata.Generation
    $address = { @($status.LoadBalancer.Ingress | ForEach-Object { $_.Ip ? $_.Ip : $_.Hostname } | Where-Object { $_ }) }

    # Not .Keys, because that returns the value of an entry with the name Keys.
    $keys = { param($Map) if ($Map) { $Map.get_Keys() } }

    $common = [ordered]@{ Name = $metadata.Name; Namespace = $metadata.Namespace; Labels = $metadata.Labels; Annotations = $metadata.Annotations }
    $extra = switch ($Kind) {
        'Namespace' { @{ Phase = $status.Phase } }
        'Node' {
            @{
                Ready          = & $condition Ready
                Schedulable    = -not $spec.Unschedulable
                KubeletVersion = $status.NodeInfo.KubeletVersion
                OSImage        = $status.NodeInfo.OsImage
                Architecture   = $status.NodeInfo.Architecture
            }
        }
        'Pod' {
            @{
                Phase        = $status.Phase
                Ready        = & $condition Ready
                RestartCount = & $count ($status.ContainerStatuses | Measure-Object RestartCount -Sum).Sum
                Images       = @($spec.Containers.Image)
                NodeName     = $spec.NodeName
                PodIP        = $status.PodIP
            }
        }
        'Deployment' {
            $replicas = & $count $spec.Replicas
            $updated = & $count $status.UpdatedReplicas
            $available = & $count $status.AvailableReplicas
            @{
                # The same rules as kubectl rollout status.
                Ready             = $observed -and $updated -eq $replicas -and $available -eq $replicas -and (& $count $status.Replicas) -eq $replicas
                Replicas          = $replicas
                ReadyReplicas     = & $count $status.ReadyReplicas
                UpdatedReplicas   = $updated
                AvailableReplicas = $available
                Images            = @($spec.Template.Spec.Containers.Image)
            }
        }
        'StatefulSet' {
            $replicas = & $count $spec.Replicas
            $ready = & $count $status.ReadyReplicas
            $updated = & $count $status.UpdatedReplicas
            # With a partition only some pods are updated, and with OnDelete none are until somebody deletes them.
            $toUpdate = $spec.UpdateStrategy.Type -eq 'OnDelete' ? 0 : $replicas - (& $count $spec.UpdateStrategy.RollingUpdate.Partition)
            @{
                Ready           = $observed -and $ready -eq $replicas -and $updated -ge $toUpdate
                Replicas        = $replicas
                ReadyReplicas   = $ready
                UpdatedReplicas = $updated
                Images          = @($spec.Template.Spec.Containers.Image)
            }
        }
        'DaemonSet' {
            $replicas = & $count $status.DesiredNumberScheduled
            $updated = & $count $status.UpdatedNumberScheduled
            $available = & $count $status.NumberAvailable
            @{
                Ready             = $observed -and $available -eq $replicas -and ($updated -eq $replicas -or $spec.UpdateStrategy.Type -eq 'OnDelete')
                Replicas          = $replicas
                ReadyReplicas     = & $count $status.NumberReady
                UpdatedReplicas   = $updated
                AvailableReplicas = $available
                Images            = @($spec.Template.Spec.Containers.Image)
            }
        }
        'Job' {
            @{
                Complete  = & $condition Complete
                Failed    = & $condition Failed
                Active    = & $count $status.Active
                Succeeded = & $count $status.Succeeded
                Images    = @($spec.Template.Spec.Containers.Image)
            }
        }
        'CronJob' {
            @{
                Schedule           = $spec.Schedule
                Suspended          = [bool]$spec.Suspend
                LastScheduleTime   = $status.LastScheduleTime
                LastSuccessfulTime = $status.LastSuccessfulTime
                Images             = @($spec.JobTemplate.Spec.Template.Spec.Containers.Image)
            }
        }
        'Service' { @{ Type = $spec.Type; ClusterIP = $spec.ClusterIP; Ports = @($spec.Ports.Port); Selector = $spec.Selector; Address = & $address } }
        'Ingress' {
            @{
                ClassName = $spec.IngressClassName
                Hosts     = @($spec.Rules.Host | Where-Object { $_ })
                TlsHosts  = @($spec.Tls.Hosts | Where-Object { $_ })
                Address   = & $address
            }
        }
        'ConfigMap' { @{ Keys = @(& $keys $Resource.Data; & $keys $Resource.BinaryData) } }
        'Secret' {
            # Return a new object without the values, because a failing test shows the value. The annotation of
            # kubectl apply also has them.
            $safe = @{}
            foreach ($key in & $keys $metadata.Annotations) {
                if ($key -ne 'kubectl.kubernetes.io/last-applied-configuration') { $safe[$key] = $metadata.Annotations[$key] }
            }
            $common.Annotations = $safe
            $common.Type = $Resource.Type
            $common.Keys = @(& $keys $Resource.Data)
            $common.Immutable = [bool]$Resource.Immutable
            return [PSCustomObject]$common
        }
        'PersistentVolume' {
            @{
                Phase         = $status.Phase
                Capacity      = Get-KubeStorage $spec.Capacity
                StorageClass  = $spec.StorageClassName
                ReclaimPolicy = $spec.PersistentVolumeReclaimPolicy
                AccessModes   = @($spec.AccessModes)
            }
        }
        'PersistentVolumeClaim' {
            @{
                Phase        = $status.Phase
                # The real size, or $null while the claim is not bound.
                Capacity     = Get-KubeStorage $status.Capacity
                StorageClass = $spec.StorageClassName
                VolumeName   = $spec.VolumeName
                AccessModes  = @($spec.AccessModes)
            }
        }
        default { @{} }
    }

    foreach ($key in & $keys $extra) { $common[$key] = $extra[$key] }
    $Resource | Add-Member -NotePropertyMembers $common -Force -PassThru
}

# The size in bytes, so that it can be compared with a number such as 10GB. PowerShell means the Gi of Kubernetes by GB.
function Get-KubeStorage($Capacity) {
    if ($Capacity -and $Capacity.ContainsKey('storage')) { $Capacity['storage'].ToInt64() }
}
