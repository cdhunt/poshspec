# Generates the test for a Kubernetes keyword. The kind of resource is the name of the keyword without Kube.
function Invoke-KubeTest([string]$Keyword, [System.Collections.IDictionary]$BoundParameters) {
    $name = $BoundParameters.Namespace ? "$($BoundParameters.Namespace)/$($BoundParameters.Target)" : $BoundParameters.Target
    if ($BoundParameters.Context) { $name += " in $($BoundParameters.Context)" }
    $bound = @{ Kind = $Keyword.Substring('Kube'.Length) }
    foreach ($key in $BoundParameters.Keys) { $bound[$key] = $BoundParameters[$key] }

    Invoke-PoshspecTest -Keyword $Keyword -CrossPlatform -BoundParameters $bound -FriendlyName $name -Getter {
        param($Bound)
        Get-KubeResource -Kind $Bound.Kind -Name $Bound.Target -Namespace $Bound.Namespace -Context $Bound.Context -KubeConfig $Bound.KubeConfig
    }
}
