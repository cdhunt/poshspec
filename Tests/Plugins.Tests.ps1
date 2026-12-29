# What a plugin module can rely on, and the rules for the plugins in this repository.

BeforeDiscovery {
    . $PSScriptRoot/Setup.ps1
    $plugins = Get-ChildItem "$PSScriptRoot/../Plugins" -Directory | ForEach-Object { @{ Plugin = $_.Name; Folder = $_.FullName } }
}

BeforeAll {
    . $PSScriptRoot/Setup.ps1

    function Get-Example([string]$Path) {
        [regex]::Matches((Get-Content -LiteralPath $Path -Raw).Replace("`r", ''), '(?ms)^```powershell\n(.*?)^```') |
            ForEach-Object { $_.Groups[1].Value }
    }
}

Describe 'The plugin of the guide' {
    # Makes the plugin exactly like docs/create-a-plugin.md says, and uses it in a new session.
    It 'works' {
        $manifest, $module, $spec = Get-Example "$PSScriptRoot/../docs/create-a-plugin.md"
        $modules = Join-Path $TestDrive modules
        $null = New-Item "$modules/poshspec.Backup" -ItemType Directory
        New-Item -ItemType $(if ($IsWindows) { 'Junction' } else { 'SymbolicLink' }) -Path "$modules/poshspec" -Target (Split-Path $ManifestPath) | Out-Null
        Push-Location "$modules/poshspec.Backup"
        try { & ([scriptblock]::Create($manifest)) } finally { Pop-Location }
        Set-Content "$modules/poshspec.Backup/poshspec.Backup.psm1" $module

        $backups = (New-Item "$TestDrive/backups" -ItemType Directory).FullName
        Set-Content "$backups/new.bak" x
        $old = (New-Item "$TestDrive/old" -ItemType Directory).FullName
        Set-Content "$old/old.bak" x
        (Get-Item "$old/old.bak").LastWriteTime = (Get-Date).AddDays(-30)
        Set-Content "$TestDrive/Guide.Tests.ps1" $spec.Replace('/var/backups', $backups)
        Set-Content "$TestDrive/Old.Tests.ps1" $spec.Replace('/var/backups', $old)

        $code = @'
$env:PSModulePath = '{0}' + [IO.Path]::PathSeparator + $env:PSModulePath
$c = New-PesterConfiguration; $c.Run.Path = '{1}/Guide.Tests.ps1', '{1}/Old.Tests.ps1'; $c.Run.PassThru = $true; $c.Output.Verbosity = 'None'
(Invoke-Pester -Configuration $c).Tests | ForEach-Object {{ "$($_.Result)|$($_.ExpandedName)|$($_.ErrorRecord)" }}
'@ -f $modules, $TestDrive
        $lines = @(pwsh -NoProfile -NonInteractive -Command $code)
        (Get-Item "$modules/poshspec").Delete()

        $lines.Count | Should-Be 6
        $lines[0] | Should-BeLikeString "Passed|Backup '*' should be newer than 2 days|"
        $lines[1] | Should-BeLikeString "Passed|Backup property 'Length' for '*' should be greater than '0'|"
        $lines[2] | Should-BeLikeString 'Passed|has a recent log|'
        $lines[3] | Should-BeLikeString 'Failed|*|Expected an item newer than 2 days, but *'
        $lines[4] | Should-BeLikeString 'Passed|*'
        $lines[5] | Should-BeLikeString 'Failed|*'
    }
}

Describe 'Invoke-PoshspecTest for a plugin' {
    BeforeAll {
        $plugin = New-Module poshspec.Fake {
            function Assert-Odd($Because) { if (@($input)[0] % 2 -eq 0) { throw "Expected an odd number, because $Because" } }
            function Get-Hidden($Name) { [PSCustomObject]@{ Value = [int]$Name } }
            function Number {
                [CmdletBinding(DefaultParameterSetName = 'Exist')]
                param([Parameter(Mandatory, Position = 1)][string]$Target, [Parameter(Position = 2)][string]$Property)
                dynamicparam { Get-PoshspecOperatorParameter -NotExist }
                end { Invoke-PoshspecTest -Keyword Number -CrossPlatform -BoundParameters $PSBoundParameters -Getter { param($Bound) Get-Hidden $Bound.Target } }
            }
            function OddNumber {
                [CmdletBinding()]
                param([Parameter(Mandatory)][string]$Target, [string]$Because)
                Invoke-PoshspecTest -Keyword OddNumber -CrossPlatform -BoundParameters $PSBoundParameters -Expectation 'be odd <now>' -Getter {
                    param($Bound) (Get-Hidden $Bound.Target).Value
                } -Assertion { param($Bound) $input | Assert-Odd -Because $Bound.Because }
            }
            function Broken { Invoke-PoshspecTest -Keyword Broken -BoundParameters @{ Target = 'x' } -Getter { } -Assertion { } }
            Export-ModuleMember Number, OddNumber, Broken
        }
        Import-Module $plugin -Force
    }
    AfterAll { Remove-Module poshspec.Fake -ErrorAction Ignore }

    It 'runs a getter that uses private functions of the plugin' {
        $tests = Invoke-Spec { Describe d { Number 5 Value -Be 5; Number 5 Value -Be 6; Number 5 -NotExist } }
        $tests.Result -join ',' | Should-Be 'Passed,Failed,Failed'
        $tests[0].ExpandedName | Should-Be "Number property 'Value' for '5' should be '5'"
    }

    It 'runs an assertion of the plugin' {
        $tests = Invoke-Spec { Describe d { OddNumber 5; OddNumber 6 -Because 'x' } }
        $tests.Result -join ',' | Should-Be 'Passed,Failed'
        $tests[0].ExpandedName | Should-Be "OddNumber '5' should be odd <now>"
        "$($tests[1].ErrorRecord)" | Should-BeLikeString '*Expected an odd number, because x*'
    }

    It 'needs an expectation with an assertion' {
        { Broken } | Should-Throw -ExceptionMessage 'Broken: -Assertion needs*'
    }
}

Describe '<Plugin>' -ForEach $plugins {
    BeforeAll {
        . "$PSScriptRoot/../Plugins/Setup.ps1" $Plugin
        $commands = (Get-Command -Module $Plugin).Name
        $readme = "$Folder/README.md"
    }

    It 'exports every keyword file' {
        $files = (Get-ChildItem "$(Split-Path $PluginManifestPath)/Public" -Filter *.ps1).BaseName | Sort-Object
        ($commands | Sort-Object) -join ',' | Should-Be ($files -join ',')
    }

    It 'has help with examples, and is in the README' {
        foreach ($command in $commands) {
            $help = Get-Help $command -Full
            $help.Synopsis | Should-NotBeLikeString "$command *"
            @($help.examples.example).Count | Should-BeGreaterThan 1
            Get-Content $readme -Raw | Should-MatchString "``$command``"
        }
    }

    It 'has examples that use the keywords correctly' {
        # Only discovers the tests, which checks the parameters.
        $code = foreach ($command in $commands) { (Get-Help $command -Full).examples.example.code }
        $code += Get-Example $readme | Where-Object { $_ -match '(?m)^Describe' } | ForEach-Object { $_ -replace '(?m)^Import-Module.*$' }
        $spec = Join-Path $TestDrive "$Plugin.Tests.ps1"
        Set-Content $spec "Describe d {`n$($code -join "`n")`n}"
        $configuration = New-PesterConfiguration
        $configuration.Run.Path = $spec
        $configuration.Run.SkipRun = $true
        $configuration.Run.PassThru = $true
        $configuration.Output.Verbosity = 'None'
        $result = Invoke-Pester -Configuration $configuration
        "$($result.Containers.ErrorRecord)" | Should-Be ''
        $result.TotalCount | Should-BeGreaterThan $commands.Count
    }

    It 'does not build code from strings' {
        Get-ChildItem (Split-Path $PluginManifestPath) -Include *.ps1, *.psm1 -Recurse |
            Select-String 'Invoke-Expression|\[scriptblock\]::Create|ExpandString' | Should-BeNull
    }
}
