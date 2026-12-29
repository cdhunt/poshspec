# Fast tests with stand-ins for the Az commands. Tests/Integration uses the real ones.

BeforeDiscovery {
    . $PSScriptRoot/../../Setup.ps1 poshspec.Azure
    $special = 'AzResourceGroup', 'AzSqlDatabase'
    $keywords = (Get-Command -Module poshspec.Azure).Name | Where-Object { $_ -notin $special }
}

BeforeAll {
    . $PSScriptRoot/../../Setup.ps1 poshspec.Azure

    # The stand-ins hide the real commands, if those are installed. They return their arguments.
    foreach ($command in (Get-Command -Module poshspec.Azure).Name) {
        Set-Item "function:global:Get-$command" {
            [CmdletBinding()]
            param($Name, $DiskName, $VaultName, $DatabaseName, $ServerName, $ResourceGroupName, $ResourceType, [switch]$ExpandProperties, [switch]$Status)
            $id = "$Name$DiskName$VaultName$DatabaseName"
            if (-not $id) { $id = $ServerName }
            if ($id -eq 'none') { throw [Microsoft.PowerShell.Commands.HttpResponseException]::new('x', [System.Net.Http.HttpResponseMessage]::new('NotFound')) }
            if ($id -eq 'denied') { throw [Microsoft.PowerShell.Commands.HttpResponseException]::new('not authorized', [System.Net.Http.HttpResponseMessage]::new('Forbidden')) }
            [PSCustomObject]@{
                Id = $id; Group = $ResourceGroupName; Server = $ServerName; Type = $ResourceType
                Statuses = @{ Code = 'ProvisioningState/succeeded'; DisplayStatus = 'x' }, @{ Code = 'PowerState/running'; DisplayStatus = $(if ($Status) { 'VM running' }) }
            }
        }
    }
}
AfterAll { Remove-Item function:global:Get-Az* }

Describe 'Azure keywords' {
    It '<_> finds the resource by name and resource group' -ForEach $keywords {
        $tests = Invoke-Spec -Data @{ K = $_ } {
            param($K)
            Describe d {
                & $K web rg Id -Be web
                & $K web rg Group -Be rg
                & $K web rg Id -Be x
                & $K none rg
                & $K none rg -NotExist
                & $K denied rg
                & $K denied rg -NotExist
            }
        }
        $tests.Result -join ',' | Should-Be 'Passed,Passed,Failed,Failed,Passed,Failed,Failed'
        $tests[0].ExpandedName | Should-Be "$_ property 'Id' for 'rg/web' should be 'web'"
        "$($tests[6].ErrorRecord)" | Should-MatchString 'not authorized'
    }

    It 'finds a database by its server too, a group by name only, and a resource by type' {
        $tests = Invoke-Spec {
            Describe d {
                AzSqlDatabase db sql rg Id -Be db
                AzSqlDatabase db sql rg Server -Be sql
                AzSqlDatabase none sql rg -NotExist
                AzResourceGroup rg Id -Be rg
                AzResource x rg Type -ResourceType a/b -Be a/b
            }
        }
        "$($tests.ErrorRecord)" | Should-Be ''
        $tests[0].ExpandedName | Should-Be "AzSqlDatabase property 'Id' for 'rg/sql/db' should be 'db'"
    }

    It 'gets the power state of a virtual machine' {
        (Invoke-Spec { Describe d { AzVM web rg PowerState -Be 'VM running'; AzVM none rg PowerState -Be 'VM running' } }).Result -join ',' |
            Should-Be 'Passed,Failed'
    }

    It 'says which module is missing' {
        $test = Invoke-Spec {
            Describe d {
                BeforeAll { Mock Get-Command -ModuleName poshspec.Azure { } }
                AzDisk x rg -NotExist
            }
        }
        $test.Result | Should-Be 'Failed'
        "$($test.ErrorRecord)" | Should-MatchString 'Install-PSResource Az\.Compute'
    }
}
