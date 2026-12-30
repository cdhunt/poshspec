#Requires -Version 7.6
<#
.SYNOPSIS
    Builds, tests or publishes poshspec and its plugins, with bob.builder.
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
$publish = @{ Module = $Module; Repository = $Repository; WhatIf = [bool]$WhatIfPreference }
# -WhatIf is only for publishing. The build has to create files.
$WhatIfPreference = $false

if (-not (Get-Module bob.builder -ListAvailable | Where-Object { $_.Version -ge '1.1' -and $_.Version -lt '2.0' })) {
    Install-PSResource -Name bob.builder -Version '[1.1,2.0)' -Repository PSGallery -TrustRepository
}
Import-Module bob.builder -MinimumVersion 1.1 -MaximumVersion 1.999.999

$folders = @('.') + (Get-ChildItem (Join-Path $PSScriptRoot 'Plugins') -Directory | ForEach-Object { "Plugins/$($_.Name)" })
$settings = foreach ($folder in $folders) {
    $name = if ($folder -eq '.') { 'poshspec' } else { Split-Path $folder -Leaf }
    @{
        Name     = $name
        Path     = $folder
        Manifest = "$name.psd1"
        Files    = "$name.psm1", 'Public', 'Private', 'CHANGELOG.md', 'en-US?', 'lib?', 'THIRD-PARTY-NOTICES.txt?'
    }
}
if ($Module -notin $settings.Name) { throw "There is no module '$Module'. Choose from: $($settings.Name -join ', ')." }

$test = @{
    Path        = $folders | ForEach-Object { "$_/Tests" }
    # Docs.Tests.ps1 checks the links in the documentation
    Include     = 'Plugins', 'docs', 'README.md', 'LICENSE', 'CHANGELOG.md', 'poshspecdemo.ps1', '.github'
    Parallel    = 4
    Environment = @{ POSHSPEC_MANIFEST = '{Output}/poshspec/poshspec.psd1' }
}

# Publish always builds and tests first. Test also updates Release.
$target = if ($Task -eq 'Test') { 'Build', 'Test' } else { $Task }

Invoke-ModuleBuild $target -Settings $settings -OutputPath Release -Test $test -Parameter @{ PublishSettings = $publish } -Tasks {
    # Downloads the packages in each Library.psd1 from nuget.org, and checks their hash. Does nothing if lib is up to date.
    # The libraries are saved in the project, so that the plugin also works from source.
    Task Prepare {
        foreach ($folder in Get-ChildItem "$ProjectRoot/Plugins" -Directory) {
            $list = Join-Path $folder.FullName 'Library.psd1'
            if (-not (Test-Path $list)) { continue }
            $library = Import-PowerShellDataFile $list
            $lib = Join-Path $folder.FullName 'lib'
            $stamp = Join-Path $lib 'library.txt'
            $wanted = ($library.Packages | ForEach-Object { "$($_.Name) $($_.Version) $($_.Hash)" }) -join "`n"
            if ((Test-Path $stamp) -and (Get-Content $stamp -Raw).Trim() -eq $wanted) { continue }

            if (Test-Path $lib) { Remove-Item $lib -Recurse -Force }
            $null = New-Item $lib -ItemType Directory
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
            # Written last, so that an interrupted download starts again
            Set-Content $stamp $wanted
        }
    }

    # Every module has its own version, so this publishes only one of them
    Task Publish -DependsOn Build, Test {
        $settings = $using:PublishSettings
        if (-not $env:PSGALLERY_API_KEY) { throw 'Set $env:PSGALLERY_API_KEY to the API key of the repository.' }
        $release = Join-Path $ProjectRoot 'Release'
        # A plugin can only be packaged if PowerShell finds the poshspec that it requires
        $env:PSModulePath = $release + [IO.Path]::PathSeparator + $env:PSModulePath
        Publish-PSResource -Path (Join-Path $release $settings.Module) -Repository $settings.Repository -ApiKey $env:PSGALLERY_API_KEY -WhatIf:$settings.WhatIf
    }
}
