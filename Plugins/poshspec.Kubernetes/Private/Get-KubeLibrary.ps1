# Loads the Kubernetes client library and returns its assembly. It gets a load context of its own, so that it can not
# clash with another version of YamlDotNet, which other modules use too. An assembly stays loaded until PowerShell ends.
function Get-KubeLibrary {
    $folder = Join-Path (Split-Path $PSScriptRoot) 'lib'
    $context = [System.Runtime.Loader.AssemblyLoadContext]::All | Where-Object Name -EQ $folder | Select-Object -First 1
    if (-not $context) {
        $files = @(Get-ChildItem $folder -Filter *.dll -ErrorAction Ignore)
        if (-not $files) { throw "The Kubernetes client library is not in $folder. In a copy of the source, run ./Build.ps1 first." }
        $context = [System.Runtime.Loader.AssemblyLoadContext]::new($folder)
        foreach ($file in $files) { $null = $context.LoadFromAssemblyPath($file.FullName) }
    }
    $context.Assemblies | Where-Object { $_.GetName().Name -eq 'KubernetesClient' }
}
