<#
.SYNOPSIS
    Reads one resource from the cluster. Returns nothing if it does not exist. Any other error is thrown.
.PARAMETER Kind
    The kind of resource, such as Pod.
#>
function Get-KubeResource([string]$Kind, [string]$Name, [string]$Namespace, [string]$Context, [string]$KubeConfig) {
    $group = switch ($Kind) {
        { $_ -in 'Deployment', 'StatefulSet', 'DaemonSet' } { 'AppsV1' }
        { $_ -in 'Job', 'CronJob' } { 'BatchV1' }
        'Ingress' { 'NetworkingV1' }
        default { 'CoreV1' }
    }
    $client = Get-KubeClient -Context $Context -KubeConfig $KubeConfig
    try {
        $resource = Read-KubeObject $client $group $Kind $Name $Namespace
    }
    catch {
        $exception = $_.Exception
        while ($exception.InnerException -and -not $exception.Response) { $exception = $exception.InnerException }
        $answer = $exception.Response.Content
        # Only Kubernetes itself gives this reason. Another web server, or a wrong address, can also answer 404.
        if ($exception.Response.StatusCode -eq 'NotFound' -and $answer -match '"reason"\s*:\s*"NotFound"') { return }
        if ($answer -match '"message"\s*:\s*"((?:[^"\\]|\\.)*)"') { throw "Kubernetes answered: $($Matches[1] -replace '\\(.)', '$1')" }
        throw $exception
    }
    finally { $client.Dispose() }
    Add-KubeProperty $Kind $resource
}

# Calls a method of the library, such as CoreV1OperationsExtensions.ReadNamespacedPod(client, name, namespace, pretty).
function Read-KubeObject($Client, [string]$Group, [string]$Kind, [string]$Name, [string]$Namespace) {
    $type = (Get-KubeLibrary).GetType("k8s.$($Group)OperationsExtensions")
    if ($Namespace) { $type.GetMethod("ReadNamespaced$Kind").Invoke($null, @($Client, $Name, $Namespace, $null)) }
    else { $type.GetMethod("Read$Kind").Invoke($null, @($Client, $Name, $null)) }
}
