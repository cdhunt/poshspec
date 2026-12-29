# Tests in YAML, TOML, JSON and PSD1 files. Uses the real module Import-ConfigData.

BeforeAll {
    . $PSScriptRoot/Setup.ps1

    function New-DataFile([string]$Name, [string]$Content) {
        $file = Join-Path $TestDrive $Name
        Set-Content -LiteralPath $file $Content
        $file
    }

    # Runs data files, and returns the result of Pester.
    function Invoke-DataFile([string[]]$Path, [hashtable]$Configuration = @{}) {
        Invoke-Poshspec $Path -Output None -PassThru -Configuration $Configuration
    }

    # Returns the error of a data file with a mistake.
    function Get-DataFileError([string]$Content, [string]$Name = 'bad.yaml') {
        $result = Invoke-DataFile (New-DataFile $Name $Content)
        $result.Result | Should-Be 'Failed'
        $result.FailedContainersCount | Should-Be 1
        "$($result.Containers[0].ErrorRecord[0])"
    }
}

Describe 'Formats' {
    BeforeAll {
        $here = (Resolve-Path $PSScriptRoot).Path.Replace('\', '/')
        $suites = @{
            'suite.yaml' = @'
describe: Suite
tags: [web, prod]
tests:
  - file: HERE/Setup.ps1
  - File: HERE/none.txt
    NotExist: true
  - Describe: Inner <x>
    Tests:
      - File: HERE/Setup.ps1
        Property: Length
        BeGreaterThan: 1GB
        Because: it is a test
  - File: HERE/Setup.ps1
    ContentMatch: Import-Module
  - File: HERE/Setup.ps1
    Property: PSIsContainer
    Be: false
'@
            'suite.toml' = @'
Describe = "Suite"
Tags = ["web", "prod"]
[[Tests]]
File = "HERE/Setup.ps1"
[[Tests]]
File = "HERE/none.txt"
NotExist = true
[[Tests]]
Describe = "Inner <x>"
[[Tests.Tests]]
File = "HERE/Setup.ps1"
Property = "Length"
BeGreaterThan = "1GB"
Because = "it is a test"
[[Tests]]
File = "HERE/Setup.ps1"
ContentMatch = "Import-Module"
[[Tests]]
File = "HERE/Setup.ps1"
Property = "PSIsContainer"
Be = false
'@
            'suite.json' = @'
{ "describe": "Suite", "tags": ["web", "prod"], "tests": [
  { "file": "HERE/Setup.ps1" },
  { "File": "HERE/none.txt", "notExist": true },
  { "Describe": "Inner <x>", "Tests": [
    { "File": "HERE/Setup.ps1", "Property": "Length", "BeGreaterThan": "1GB", "Because": "it is a test" } ] },
  { "File": "HERE/Setup.ps1", "contentMatch": "Import-Module" },
  { "File": "HERE/Setup.ps1", "Property": "PSIsContainer", "Be": false } ] }
'@
            'suite.psd1' = @'
@{
    Describe = 'Suite'
    Tags     = 'web', 'prod'
    Tests    = @(
        @{ File = 'HERE/Setup.ps1' }
        @{ File = 'HERE/none.txt'; NotExist = $true }
        @{ Describe = 'Inner <x>'; Tests = @(
            @{ File = 'HERE/Setup.ps1'; Property = 'Length'; BeGreaterThan = 1GB; Because = 'it is a test' }
        ) }
        @{ File = 'HERE/Setup.ps1'; ContentMatch = 'Import-Module' }
        @{ File = 'HERE/Setup.ps1'; Property = 'PSIsContainer'; Be = $false }
    )
}
'@
        }
        $files = foreach ($name in $suites.Keys) { New-DataFile $name $suites[$name].Replace('HERE', $here) }
    }

    It 'gives the same tests as PowerShell for <_>' -ForEach 'suite.yaml', 'suite.toml', 'suite.json', 'suite.psd1' {
        $expected = Invoke-Spec -Data @{ Setup = "$here/Setup.ps1"; None = "$here/none.txt" } {
            param($Setup, $None)
            Describe Suite {
                File $Setup
                File $None -NotExist
                Describe 'Inner `<x`>' { File $Setup Length -BeGreaterThan 1GB -Because 'it is a test' }
                File $Setup -ContentMatch Import-Module
                File $Setup PSIsContainer -Be $false
            }
        }
        $result = Invoke-DataFile (Join-Path $TestDrive $_)

        # 1GB is a number in PSD1, and text in the other formats.
        ($result.Tests.ExpandedPath -replace '1GB', '1073741824') -join "`n" | Should-BeString ($expected.ExpandedPath -join "`n")
        # Pester lists the tests of inner blocks last.
        $result.Tests.Result -join ',' | Should-Be 'Passed,Passed,Passed,Passed,Failed'
        "$($result.Failed[0].ErrorRecord)" | Should-BeLikeString "*because it is a test, but got*"
        $result.Containers[0].Blocks[0].Tag -join ',' | Should-Be 'web,prod'
    }

    It 'runs several files, found with a wildcard' {
        $result = Invoke-DataFile "$TestDrive/suite.*"
        $result.Containers.Count | Should-Be 4
        $result.TotalCount | Should-Be 20
    }

    It 'reads every kind of value' {
        $data = InModuleScope poshspec -Parameters @{
            Yaml = New-DataFile values.yaml "Null: null`nList: [1]`nKeys: x`nEmpty: []"
            Toml = New-DataFile values.toml 'Day = 2026-01-02T03:04:05'
        } {
            param($Yaml, $Toml)
            Import-PoshspecData $Yaml
            Import-PoshspecData $Toml
        }
        $data[0]['null'] | Should-BeNull
        $data[0].Contains('null') | Should-BeTrue
        $data[0]['list'] -is [array] | Should-BeTrue
        $data[0]['empty'] -is [array] | Should-BeTrue
        $data[0]['keys'] | Should-Be 'x'
        $data[1]['day'] | Should-Be ([datetime]'2026-01-02T03:04:05')
    }

    It 'can expect null and a list, and accepts the other names of parameters' {
        $file = New-DataFile expect.yaml @'
Tests:
  - RunningProcess: a
    Property: Nothing
    Be: null
  - RunningProcess: a
    Property: Items
    Be: [1, 2]
  - TcpPort: localhost
    Port: 1
    Property: TcpTestSucceeded
    Be: false
'@
        $tests = Invoke-Spec -Data @{ File = $file } {
            param($File)
            Describe d {
                BeforeAll { Mock Get-Process -ModuleName poshspec { [PSCustomObject]@{ Nothing = $null; Items = 1, 2 } } }
                Import-PoshspecTest $File
            }
        }
        $tests.Result -join ',' | Should-Be 'Passed,Passed,Passed'
        $tests[0].ExpandedPath | Should-Be "d.expect.RunningProcess property 'Nothing' for 'a' should be `$null"
        $tests[2].ExpandedName | Should-Be "TcpPort property 'TcpTestSucceeded' for 'localhost' at '1' should be `$False"
    }

    It 'reads a file with brackets in its name' {
        (Invoke-DataFile (New-DataFile 'web[1].yaml' "Tests: [{ File: '$here/Setup.ps1' }]")).PassedCount | Should-Be 1
    }
}

Describe 'Mistakes' {
    It 'explains: <Expected>' -ForEach @(
        @{ Yaml = '- File: a'; Expected = 'bad.yaml: the file must have a list named Tests.' }
        @{ Yaml = ''; Expected = 'bad.yaml: the file must have a list named Tests.' }
        @{ Yaml = 'Describe: a'; Expected = 'bad.yaml: Tests must be a list with at least one test.' }
        @{ Yaml = 'Tests: []'; Expected = 'bad.yaml: Tests must be a list with at least one test.' }
        @{ Yaml = 'Tests: [a'; Expected = 'bad.yaml: While parsing*' }
        @{ Yaml = "Test: 1`nTests: [{ File: a }]"; Expected = "bad.yaml: a group has no field 'Test'. Use *" }
        @{ Yaml = 'Tests: [text]'; Expected = "bad.yaml: test 1: expected a keyword *found 'text'." }
        @{ Yaml = 'Tests: [{ Tests: [{ File: a }] }]'; Expected = 'bad.yaml: test 1: a group needs a name in Describe.' }
        @{ Yaml = 'Tests: [{ Describe: a, Tests: [{ File: a, Bee: 1 }] }]'; Expected = "bad.yaml: test 1.1: File has no field 'Bee'. Use *NotExist*" }
        @{ Yaml = 'Tests: [{ Describe: a, Plugins: [b], Tests: [{ File: a }] }]'; Expected = "bad.yaml: test 1: a group has no field 'Plugins'*" }
        @{ Yaml = 'Tests: [{ File: a, ErrorAction: Ignore }]'; Expected = "bad.yaml: test 1: File has no field 'ErrorAction'*" }
        @{ Yaml = 'Tests: [{ File: a, Folder: b }]'; Expected = 'bad.yaml: test 1: a test can have one keyword*' }
        @{ Yaml = 'Tests: [{ File: a, Path: b }]'; Expected = 'bad.yaml: test 1: File has two values for Target.' }
        @{ Yaml = 'Tests: [{ File: [a, b] }]'; Expected = "bad.yaml: test 1: File needs one value for 'File'." }
        @{ Yaml = 'Tests: [{ File: }]'; Expected = "bad.yaml: test 1: File needs one value for 'File'." }
        @{ Yaml = 'Tests: [{ File: a, Property: b, Be: { c: d } }]'; Expected = "bad.yaml: test 1: File cannot use a table for 'Be'." }
        @{ Yaml = 'Tests: [{ File: a, Property: b, Be: 1, Match: 2 }]'; Expected = 'bad.yaml: test 1: File can have only one operator*' }
        @{ Yaml = 'Tests: [{ File: a, Be: 1 }]'; Expected = "bad.yaml: test 1: File 'a': -Be needs a property to compare." }
        @{ Yaml = 'Tests: [{ TcpPort: a, Property: TcpTestSucceeded }]'; Expected = 'bad.yaml: test 1: TcpPort also needs Port (or Qualifier).' }
        @{ Yaml = 'Tests: [{ Http: a, Property: b }]'; Expected = 'bad.yaml: test 1: Http: *StatusCode*' }
    ) {
        Get-DataFileError $Yaml | Should-BeLikeString $Expected
    }

    # The other formats lose one of the two before poshspec can see it.
    It 'reports a field that is there twice in JSON' {
        Get-DataFileError '{ "Tests": [{ "File": "a", "FILE": "b" }] }' bad.json | Should-BeLikeString "bad.json: The field 'FILE' is there twice.*"
    }

    It 'shows all mistakes, of all files, at once' {
        $one = New-DataFile one.yaml 'Tests: [{ Fil: a }, { File: a }, { File: a, Bee: 1 }]'
        $two = New-DataFile two.yaml 'Tests: [{ File: a, Bee: 1 }]'
        $message = { Invoke-Spec -Data @{ File = $one, $two } { param($File) Import-PoshspecTest $File } } | Should-Throw
        "$message" -replace ': .*' -replace "`r" | Should-Be "one.yaml`none.yaml`ntwo.yaml"
        "$message" | Should-MatchString 'test 1: .*\s+.*test 3: '
    }

    It 'never runs a command that is not a keyword: <_>' -ForEach @(
        'Remove-Item', 'Get-Process', 'Assert-BePresent', 'Import-PoshspecTest', 'poshspec\File', 'Get-PoshspecItem', 'Describe2', 'whoami'
    ) {
        Get-DataFileError "Tests: [{ '$_': '$($TestDrive.ToString().Replace('\', '/'))' }]" | Should-BeLikeString "bad.yaml: test 1: there is no keyword in '$_'*"
        Test-Path $TestDrive | Should-BeTrue
    }

    It 'does not run code in a PSD1 file' {
        Get-DataFileError '@{ Tests = @(@{ File = (Get-Date) }) }' bad.psd1 | Should-BeLikeString 'bad.psd1: *dynamic expression*'
    }

    It 'does not accept <Name>' -ForEach @(
        @{ Name = 'none.yaml'; Expected = "There is no data file '*none.yaml'." }
        @{ Name = '*.nothing'; Expected = "There is no data file '*.nothing'." }
        @{ Name = 'data.txt'; Expected = "'*data.txt' is not a data file.*" }
        @{ Name = ''; Expected = "'*' is a folder.*" }
    ) {
        $null = New-DataFile data.txt x
        { Invoke-Poshspec (Join-Path $TestDrive $Name) -Output None } | Should-Throw -ExceptionMessage $Expected
    }

    It 'explains how to install Import-ConfigData' {
        Mock Import-Module -ModuleName poshspec { throw 'not found' }
        $file = New-DataFile data.yaml 'Tests: [{ File: a }]'
        { Import-PoshspecTest $file } | Should-Throw -ExceptionMessage '*Install-PSResource Import-ConfigData (not found)'
    }
}

Describe 'Plugins' {
    BeforeAll {
        # A plugin, and a module that is not one. If that is ever loaded, it leaves a file.
        foreach ($name in 'poshspec.DataFake', 'NoPlugin') {
            $folder = (New-Item "$TestDrive/modules/$name" -ItemType Directory -Force).FullName
            $required = if ($name -eq 'NoPlugin') { @() } else { @('poshspec') }
            New-ModuleManifest "$folder/$name.psd1" -RootModule "$name.psm1" -RequiredModules $required -FunctionsToExport 'Number', 'Get-Number'
        }
        Set-Content "$TestDrive/modules/NoPlugin/NoPlugin.psm1" "Set-Content '$TestDrive/loaded.txt' x"
        Set-Content "$TestDrive/modules/poshspec.DataFake/poshspec.DataFake.psm1" @'
function Get-Number { }
function Number {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param([Parameter(Mandatory, Position = 1)][string]$Target, [Parameter(Position = 2)][string]$Property)
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }
    end { Invoke-PoshspecTest -Keyword Number -CrossPlatform -BoundParameters $PSBoundParameters -Getter { param($Bound) [PSCustomObject]@{ Value = [int]$Bound.Target } } }
}
'@
        $modulePath = $env:PSModulePath
        $env:PSModulePath = "$TestDrive/modules" + [IO.Path]::PathSeparator + $modulePath
    }
    AfterAll {
        $env:PSModulePath = $modulePath
        Remove-Module poshspec.DataFake -ErrorAction Ignore
    }

    It 'needs the plugin in the file, also if it is already loaded' {
        Get-DataFileError 'Tests: [{ Number: 5 }]' | Should-BeLikeString '*test 1: there is no keyword in*Plugins*'
        $file = New-DataFile plugin.yaml "Plugins: [poshspec.DataFake]`nTests: [{ Number: 5, Property: Value, Be: 5 }, { Number: 5, NotExist: true }]"
        (Invoke-DataFile $file).Tests.Result -join ',' | Should-Be 'Passed,Failed'
        Get-DataFileError 'Tests: [{ Number: 5 }]' | Should-BeLikeString '*test 1: there is no keyword in*'
        Get-DataFileError "Plugins: [poshspec.DataFake]`nTests: [{ Get-Number: 5 }]" | Should-BeLikeString '*test 1: there is no keyword in*'
    }

    It 'does not load <Plugin>' -ForEach @(
        @{ Plugin = 'NoPlugin'; Expected = '*is not a poshspec plugin*' }
        @{ Plugin = 'poshspec.None'; Expected = '*is not installed.' }
        @{ Plugin = './NoPlugin.psd1'; Expected = '*is not the name of a module.' }
        @{ Plugin = 'NoPlugin.psm1'; Expected = '*is not the name of a module.' }
        @{ Plugin = 'C:\NoPlugin'; Expected = '*is not the name of a module.' }
        @{ Plugin = 'No*'; Expected = '*is not the name of a module.' }
    ) {
        Get-DataFileError "Plugins: ['$Plugin']`nTests: [{ File: a }]" | Should-BeLikeString $Expected
        "$TestDrive/loaded.txt" | Test-Path | Should-BeFalse
    }
}

Describe 'Invoke-Poshspec' {
    BeforeAll {
        $good = New-DataFile good.yaml "Tags: [good]`nTests: [{ File: '$($PSCommandPath.Replace('\', '/'))' }]"
        $bad = New-DataFile failing.yaml "Tags: [bad]`nTests: [{ File: /none/such }]"
    }

    It 'uses the configuration, and does not change it' {
        $configuration = New-PesterConfiguration @{ Filter = @{ Tag = 'good' } }
        $result = Invoke-Poshspec $good, $bad -Output None -PassThru -Configuration $configuration
        $result.PassedCount | Should-Be 1
        $result.FailedCount | Should-Be 0
        $result.NotRunCount | Should-Be 1
        $configuration.Run.PassThru.Value | Should-BeFalse
        $configuration.Run.Container.Value | Should-BeNull
        $configuration.Output.Verbosity.IsModified | Should-BeFalse
    }

    It 'returns nothing without PassThru' {
        Invoke-Poshspec $good -Output None | Should-BeNull
    }

    It 'works in a new session, loads Import-ConfigData only when needed, and sets the exit code' {
        $code = "Import-Module '$ManifestPath'; [bool](Get-Module Import-ConfigData, powershell-yaml); Invoke-Poshspec '{0}' -Configuration @{{ Run = @{{ Exit = `$true }} }}"
        $text = pwsh -NoProfile -NonInteractive -Command ($code -f $good) | Out-String
        $LASTEXITCODE | Should-Be 0
        $text | Should-MatchString '^False'
        # The default is Detailed, which shows the tests that pass.
        $text | Should-MatchString "\[\+\] File 'DataFiles.Tests.ps1' should exist"
        $null = pwsh -NoProfile -NonInteractive -Command ($code -f $bad)
        $LASTEXITCODE | Should-Be 1
    }
}
