BeforeDiscovery {
    . $PSScriptRoot\Setup.ps1
    $commands = (Get-Command -Module poshspec -CommandType Function).Name
}
BeforeAll { . $PSScriptRoot\Setup.ps1 }

Describe 'Module' {
    It 'has a valid manifest' {
        $manifest = Test-ModuleManifest -Path $ManifestPath
        $manifest.PowerShellVersion | Should-Be ([version]'7.4')
    }

    It 'exports every keyword file' {
        $files = (Get-ChildItem (Join-Path (Split-Path $ManifestPath) 'Public') -Filter *.ps1 -Recurse).BaseName | Sort-Object
        $exported = (Get-Command -Module poshspec -CommandType Function).Name | Sort-Object
        ($exported -join ',') | Should-Be ($files -join ',')
    }

    It 'exports a Should alias for every assertion' {
        (Get-Command -Module poshspec -CommandType Alias).Count | Should-Be 5
    }

    It 'does not build code from strings' {
        $root = Split-Path $ManifestPath
        $files = Get-ChildItem "$root/Public", "$root/Private", "$root/poshspec.psm1" -Include *.ps1, *.psm1 -Recurse
        $files.Count | Should-BeGreaterThan 30
        $files |
            Select-String 'Invoke-Expression|\[scriptblock\]::Create|ExpandString' |
            Should-BeNull
    }

    # Service, Volume and other names with a matching Get- command do not auto-load the module, because PowerShell
    # resolves them to Get-Service and so on first. That is why the documentation says to import poshspec.
    It 'loads by itself in a new session for a name without a Get- command' {
        $root = Join-Path $TestDrive modules
        New-Item -ItemType $(if ($IsWindows) { 'Junction' } else { 'SymbolicLink' }) -Path "$root/poshspec" -Target (Split-Path $ManifestPath) -Force
        $code = "`$env:PSModulePath = '$root$([IO.Path]::PathSeparator)' + `$env:PSModulePath; (Get-Command AppPool).Source"
        pwsh -NoProfile -Command $code | Should-Be 'poshspec'
        (Get-Item "$root/poshspec").Delete()
    }

    It '<_> has help with an example' -ForEach $commands {
        $help = Get-Help $_ -Full
        $help.Synopsis | Should-NotBeLikeString "$_ *"
        @($help.examples.example).Count | Should-BeGreaterThan 0
    }
}
