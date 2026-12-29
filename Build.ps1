#Requires -Version 7.4
<#
.SYNOPSIS
    Builds, tests or publishes poshspec and its plugins.
.DESCRIPTION
    Build    Copies the files of every module to its own folder in Release. Downloads the .NET libraries of a plugin
             that has a Library.psd1, to its folder lib.
    Test     Builds, then runs all tests against the built copies. Test files run in parallel, each in its own process.
    Publish  Tests, then publishes the built copy of one module. Needs an API key in $env:PSGALLERY_API_KEY.

    poshspec and every plugin in Plugins have their own version, in their manifest, and their own CHANGELOG.md.
.PARAMETER Module
    The module to publish: poshspec, or the name of a folder in Plugins.
.EXAMPLE
    ./Build.ps1 -Task Test
.EXAMPLE
    ./Build.ps1 -Task Publish -Module poshspec.Sql
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateSet('Build', 'Test', 'Publish')]
    [string]$Task = 'Build',

    [string]$Module = 'poshspec',

    [string]$Repository = 'PSGallery'
)

$ErrorActionPreference = 'Stop'
$release = Join-Path $PSScriptRoot 'Release'
$content = 'Public', 'Private', 'README.md', 'CHANGELOG.md'
$optional = 'en-US', 'lib', 'THIRD-PARTY-NOTICES.txt'
$sources = [ordered]@{ poshspec = $PSScriptRoot }
foreach ($plugin in Get-ChildItem (Join-Path $PSScriptRoot 'Plugins') -Directory) { $sources[$plugin.Name] = $plugin.FullName }
if (-not $sources.Contains($Module)) { throw "There is no module '$Module'. Choose from: $($sources.Keys -join ', ')." }

# Downloads the packages in Library.psd1 from nuget.org, and checks their hash. Does nothing if lib is up to date.
function Restore-Library([string]$Source) {
    $list = Join-Path $Source 'Library.psd1'
    if (-not (Test-Path $list)) { return }
    $library = Import-PowerShellDataFile $list
    $lib = Join-Path $Source 'lib'
    $stamp = Join-Path $lib 'library.txt'
    $wanted = ($library.Packages | ForEach-Object { "$($_.Name) $($_.Version) $($_.Hash)" }) -join "`n"
    if ((Test-Path $stamp) -and (Get-Content $stamp -Raw).Trim() -eq $wanted) { return }

    if (Test-Path $lib) { Remove-Item $lib -Recurse -Force -WhatIf:$false }
    $null = New-Item $lib -ItemType Directory -WhatIf:$false
    foreach ($package in $library.Packages) {
        $id = $package.Name.ToLowerInvariant()
        $url = "https://api.nuget.org/v3-flatcontainer/$id/$($package.Version)/$id.$($package.Version).nupkg"
        $bytes = [System.Net.Http.HttpClient]::new().GetByteArrayAsync($url).GetAwaiter().GetResult()
        $hash = [Convert]::ToHexString([System.Security.Cryptography.SHA512]::HashData($bytes))
        if ($hash -ne $package.Hash) { throw "The hash of $($package.Name) $($package.Version) is $hash, but Library.psd1 has $($package.Hash)." }
        $archive = [System.IO.Compression.ZipArchive]::new([System.IO.MemoryStream]::new($bytes))
        $entry = $archive.GetEntry("lib/$($library.Framework)/$($package.Name).dll")
        if (-not $entry) { throw "$($package.Name) $($package.Version) has no library for $($library.Framework)." }
        [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, (Join-Path $lib $entry.Name))
        Write-Host "Downloaded $($package.Name) $($package.Version)"
    }
    # Written last, so that an interrupted download starts again.
    Set-Content $stamp $wanted -WhatIf:$false
}

function Invoke-Build {
    foreach ($name in $sources.Keys) {
        $output = Join-Path $release $name
        if (Test-Path $output) { Remove-Item $output -Recurse -Force -WhatIf:$false }
        $null = New-Item $output -ItemType Directory -WhatIf:$false
        Copy-Item (Join-Path $PSScriptRoot 'LICENSE') -Destination $output -WhatIf:$false
        Restore-Library $sources[$name]
        foreach ($item in @("$name.psd1", "$name.psm1") + $content + $optional) {
            $path = Join-Path $sources[$name] $item
            if ($item -in $optional -and -not (Test-Path $path)) { continue }
            Copy-Item $path -Destination $output -Recurse -WhatIf:$false
        }
        Write-Host "Built $output"
    }
}

function Invoke-Test {
    $manifest = Join-Path $release 'poshspec/poshspec.psd1'
    if ($IsWindows -and -not (Test-Path HKCU:\Software\Pester)) {
        # Pester creates this key for TestRegistry. Parallel first runs would collide on it.
        $null = New-Item HKCU:\Software\Pester -WhatIf:$false
    }
    $files = foreach ($source in $sources.Values) { Get-ChildItem (Join-Path $source 'Tests') -Filter *.Tests.ps1 }
    $results = $files | ForEach-Object -ThrottleLimit 4 -Parallel {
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
    $output = Join-Path $release $Module
    if ($PSCmdlet.ShouldProcess("$output to $Repository", 'Publish')) {
        # A plugin can only be packaged if PowerShell finds the poshspec that it requires.
        $env:PSModulePath = $release + [IO.Path]::PathSeparator + $env:PSModulePath
        Publish-PSResource -Path $output -Repository $Repository -ApiKey $env:PSGALLERY_API_KEY
    }
}

Invoke-Build
if ($Task -in 'Test', 'Publish') { Invoke-Test }
if ($Task -eq 'Publish') { Invoke-Publish }
