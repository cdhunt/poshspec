#Requires -Version 7.4
<#
.SYNOPSIS
    Builds, tests or publishes poshspec.
.DESCRIPTION
    Build    Copies the module files to Release\poshspec.
    Test     Builds, then runs the tests against the built copy. Test files run in parallel, each in its own process.
    Publish  Tests, then publishes the built copy. Needs an API key in $env:PSGALLERY_API_KEY.

    The version comes from poshspec.psd1. Change it there, and add the version to CHANGELOG.md.
.EXAMPLE
    ./Build.ps1 -Task Test
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateSet('Build', 'Test', 'Publish')]
    [string]$Task = 'Build',

    [string]$Repository = 'PSGallery'
)

$ErrorActionPreference = 'Stop'
$output = Join-Path $PSScriptRoot 'Release/poshspec'
$content = 'poshspec.psd1', 'poshspec.psm1', 'Public', 'Private', 'en-US', 'LICENSE', 'README.md', 'CHANGELOG.md'

function Invoke-Build {
    if (Test-Path $output) { Remove-Item $output -Recurse -Force -WhatIf:$false }
    $null = New-Item $output -ItemType Directory -WhatIf:$false
    foreach ($item in $content) {
        Copy-Item (Join-Path $PSScriptRoot $item) -Destination $output -Recurse -WhatIf:$false
    }
    Write-Host "Built $output"
}

function Invoke-Test {
    $manifest = Join-Path $output 'poshspec.psd1'
    if ($IsWindows -and -not (Test-Path HKCU:\Software\Pester)) {
        # Pester creates this key for TestRegistry. Parallel first runs would collide on it.
        $null = New-Item HKCU:\Software\Pester -WhatIf:$false
    }
    $results = Get-ChildItem (Join-Path $PSScriptRoot 'Tests') -Filter *.Tests.ps1 | ForEach-Object -ThrottleLimit 4 -Parallel {
        $env:POSHSPEC_MANIFEST = $using:manifest
        $code = '& { param($Path) Import-Module Pester -MinimumVersion 6.3.0; Invoke-Pester -Path $Path -CI:$false -Output Normal; exit $LASTEXITCODE }'
        $text = pwsh -NoProfile -NonInteractive -Command "$code '$($_.FullName -replace "'", "''")'" 2>&1 | Out-String
        [PSCustomObject]@{ File = $_.Name; ExitCode = $LASTEXITCODE; Text = $text }
    }

    $results | ForEach-Object { Write-Host $_.Text }
    if (-not $results) { throw 'No test files were found.' }
    $failed = @($results | Where-Object ExitCode -NE 0)
    if ($failed) { throw "Tests failed in: $($failed.File -join ', ')" }
    Write-Host "All $(@($results).Count) test files passed."
}

function Invoke-Publish {
    if (-not $env:PSGALLERY_API_KEY) { throw 'Set $env:PSGALLERY_API_KEY to the API key of the repository.' }
    if ($PSCmdlet.ShouldProcess("$output to $Repository", 'Publish')) {
        Publish-PSResource -Path $output -Repository $Repository -ApiKey $env:PSGALLERY_API_KEY
    }
}

Invoke-Build
if ($Task -in 'Test', 'Publish') { Invoke-Test }
if ($Task -eq 'Publish') { Invoke-Publish }
