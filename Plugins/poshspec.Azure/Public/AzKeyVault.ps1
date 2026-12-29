<#
.SYNOPSIS
    Test a key vault in Azure.
.DESCRIPTION
    Test that a key vault exists, or test a property of the output of Get-AzKeyVault. Needs the module Az.KeyVault.

    Without an operator the test passes if the vault, or the property, exists. The operators are -Be, -NotBe, -Match,
    -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the vault.
.PARAMETER ResourceGroupName
    The resource group of the vault.
.PARAMETER Property
    An optional property to test. It can be a path, such as Sku.Name.
.EXAMPLE
    AzKeyVault kv-prod rg-prod
.EXAMPLE
    AzKeyVault kv-prod rg-prod EnablePurgeProtection -Be $true
.EXAMPLE
    AzKeyVault kv-prod rg-prod -NotExist
#>
function AzKeyVault {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('Name')]
        [string]$Target,

        [Parameter(Mandatory, Position = 2)]
        [string]$ResourceGroupName,

        [Parameter(Position = 3)]
        [string]$Property
    )
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }
    end {
        Invoke-AzureTest -Keyword AzKeyVault -Module Az.KeyVault -BoundParameters $PSBoundParameters -Path $ResourceGroupName, $Target -Parameters @{
            VaultName         = $Target
            ResourceGroupName = $ResourceGroupName
        }
    }
}
