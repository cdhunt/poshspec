# Makes a client like kubectl does: from KubeConfig, $env:KUBECONFIG or ~/.kube/config, or from inside a cluster.
function Get-KubeClient([string]$Context, [string]$KubeConfig) {
    $library = Get-KubeLibrary
    $type = $library.GetType('k8s.KubernetesClientConfiguration')

    if (-not $KubeConfig -and $Context) { $KubeConfig = Find-KubeConfig $Context }
    $configuration = if ($KubeConfig) {
        $path = (Resolve-Path -LiteralPath $KubeConfig -ErrorAction Stop).ProviderPath
        $type::BuildConfigFromConfigFile($path, $(if ($Context) { $Context } else { [NullString]::Value }), [NullString]::Value, $true)
    }
    else { $type::BuildDefaultConfig() }

    # The default is 100 seconds, for every test of a cluster that does not answer.
    $configuration.HttpClientTimeout = [timespan]::FromSeconds(30)
    [System.Activator]::CreateInstance($library.GetType('k8s.Kubernetes'), @($configuration, [System.Net.Http.DelegatingHandler[]]@()))
}

# The library only merges the files in $env:KUBECONFIG for the current context. For another one, find its file.
function Find-KubeConfig([string]$Context) {
    $default = Join-Path $HOME '.kube/config'
    $files = $env:KUBECONFIG ? $env:KUBECONFIG.Split([IO.Path]::PathSeparator, [StringSplitOptions]::RemoveEmptyEntries) : $default
    $type = (Get-KubeLibrary).GetType('k8s.KubernetesClientConfiguration')
    foreach ($file in $files) {
        if ((Test-Path -LiteralPath $file) -and $type::LoadKubeConfig([string]$file, $true).Contexts.Name -ccontains $Context) { return $file }
    }
    throw "The context '$Context' is not in $($files -join ', ')."
}
