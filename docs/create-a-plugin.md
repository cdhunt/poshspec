# Create a plugin

A plugin is a normal PowerShell module that adds its own keywords and assertions to poshspec. You publish it yourself, so you do not have to wait for a release of poshspec.

This example makes the plugin `poshspec.Backup`, for backup files. It has the keyword `Backup` and the assertion `Should-BeNewerThan`.

## 1. Make the module

Make a folder `poshspec.Backup`, and run this in it:

```powershell
$manifest = @{
    Path              = './poshspec.Backup.psd1'
    RootModule        = 'poshspec.Backup.psm1'
    ModuleVersion     = '1.0.0'
    Description       = 'poshspec plugin that tests backup files'
    PowerShellVersion = '7.4'
    RequiredModules   = @(@{ ModuleName = 'poshspec'; ModuleVersion = '3.2.0' })
    FunctionsToExport = 'Backup', 'Assert-BeNewerThan'
    AliasesToExport   = 'Should-BeNewerThan'
    CmdletsToExport   = @()
    Tags              = 'poshspec-plugin'
}
New-ModuleManifest @manifest
```

- **`RequiredModules`** loads poshspec and Pester together with your plugin.
- **The tag `poshspec-plugin`** lets others find it with `Find-PSResource -Tag poshspec-plugin`.

## 2. Write the keyword and the assertion

Put this in `poshspec.Backup.psm1`:

```powershell
<#
.SYNOPSIS
    Test that the piped file is newer than a number of days.
.EXAMPLE
    Get-Item /var/log/backup.log | Should-BeNewerThan -Days 2
#>
function Assert-BeNewerThan {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0)]
        [int]$Days,

        [Parameter(ValueFromPipeline)]
        [object]$Actual,

        [string]$Because
    )
    end {
        $assert = New-ShouldAssertion -Caller $PSCmdlet -Actual $Actual -Buffer $Input -As None
        $newest = @($assert.Actual()) | Sort-Object LastWriteTime | Select-Object -Last 1
        if (-not $newest -or $newest.LastWriteTime -lt (Get-Date).AddDays(-$Days)) {
            $found = if ($newest) { "the newest is from $($newest.LastWriteTime)" } else { 'there is none' }
            $assert.Fail("Expected an item newer than $Days days,<because> but $found.", @{ Because = $Because })
        }
    }
}
Set-Alias Should-BeNewerThan Assert-BeNewerThan

<#
.SYNOPSIS
    Test the newest backup file in a folder.
.EXAMPLE
    Backup /var/backups -NewerThanDays 2
.EXAMPLE
    Backup /var/backups Length -BeGreaterThan 0
#>
function Backup {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [string]$Target,

        [Parameter(Position = 2)]
        [string]$Property,

        [Parameter(Mandatory, ParameterSetName = 'NewerThanDays')]
        [int]$NewerThanDays
    )
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }
    end {
        $test = @{
            Keyword         = 'Backup'
            CrossPlatform   = $true
            BoundParameters = $PSBoundParameters
            Getter          = {
                param($Bound)
                Get-ChildItem -LiteralPath $Bound.Target -Filter *.bak -ErrorAction Stop | Sort-Object LastWriteTime | Select-Object -Last 1
            }
        }
        if ($NewerThanDays) {
            $test.Expectation = "be newer than $NewerThanDays days"
            $test.Assertion = { param($Bound) $input | Should-BeNewerThan -Days $Bound.NewerThanDays -Because $Bound.Because }
        }
        Invoke-PoshspecTest @test
    }
}

Export-ModuleMember -Function * -Alias *
```

Most keywords do not need an assertion of their own. Leave out `Expectation` and `Assertion`, and poshspec handles `-Be`, `-Match`, `-NotExist` and the other operators.

## 3. Use it

```powershell
Import-Module poshspec.Backup

Describe 'Backup' {
    Backup /var/backups -NewerThanDays 2
    Backup /var/backups Length -BeGreaterThan 0

    It 'has a recent log' {
        Get-ChildItem /var/backups | Should-BeNewerThan 2
    }
}
```

PowerShell finds the module if its folder is in one of the folders of `$env:PSModulePath`.

## What a plugin can use

These commands stay compatible within version 3 of poshspec. Other functions in poshspec are private and can change.

| Command | Use |
|---|---|
| `Invoke-PoshspecTest` | Makes the test of a keyword |
| `Get-PoshspecOperatorParameter` | Adds `-Be`, `-Match` and the other operators, and `-Because` |
| `Should-BePresent`, `Should-BeAbsent`, `Should-HaveProperty`, `Should-NotHaveProperty`, `Should-HaveValue` | [Assertions](assertions.md), also useful in an assertion of your own |

`Invoke-PoshspecTest` reads `Target`, `Property`, `Qualifier` and the operators from `BoundParameters`. Your keyword can have other parameters too. The getter and the assertion get all of them in `$Bound`, and can use the private functions of your plugin. For all options, run `Get-Help Invoke-PoshspecTest -Full`.

## Good to know

- **Getters:** follow the rules in [Create a keyword](create-a-keyword.md#2-write-a-good-getter). Above all, `-NotExist` must pass only if the target is really missing, not if access was denied.
- **Linux:** without `CrossPlatform`, the keyword fails on Linux with "only supported on Windows".
- **Names:** two modules can have a keyword with the same name. The module that was imported last wins. Use a name that is specific, like `AzDisk`.
- **Secrets:** the test name shows `Target` and `Qualifier`. Use another parameter name, or `FriendlyName`, for a value that can contain a password.
- **Mocks:** to test your plugin, mock commands with `-ModuleName poshspec.Backup`.

The plugins [poshspec.Sql](../Plugins/poshspec.Sql/README.md), [poshspec.Azure](../Plugins/poshspec.Azure/README.md) and [poshspec.Kubernetes](../Plugins/poshspec.Kubernetes/README.md) are complete examples. The last one shows how to use a .NET library.
