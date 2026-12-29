# Dot-sourced by every test file. Build.ps1 sets POSHSPEC_MANIFEST to test the built copy instead of the source.
$ManifestPath = if ($env:POSHSPEC_MANIFEST) { $env:POSHSPEC_MANIFEST } else { Join-Path (Split-Path $PSScriptRoot) 'poshspec.psd1' }
Import-Module $ManifestPath -Force

# Runs a spec in a nested Pester run and returns its tests, so that failing specs can be tested too.
function Invoke-Spec([scriptblock]$Spec, [hashtable]$Data = @{}) {
    $configuration = New-PesterConfiguration
    $configuration.Run.Container = New-PesterContainer -ScriptBlock $Spec -Data $Data
    $configuration.Run.PassThru = $true
    $configuration.Output.Verbosity = 'None'
    $result = Invoke-Pester -Configuration $configuration
    if ($result.FailedContainersCount) { throw $result.Containers.ErrorRecord[0] }
    $result.Tests
}
