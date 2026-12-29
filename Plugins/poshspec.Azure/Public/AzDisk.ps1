<#
.SYNOPSIS
    Test a managed disk in Azure.
.DESCRIPTION
    Test that a managed disk exists, or test a property of the output of Get-AzDisk. Needs the module Az.Compute.

    Without an operator the test passes if the disk, or the property, exists. The operators are -Be, -NotBe, -Match,
    -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the disk.
.PARAMETER ResourceGroupName
    The resource group of the disk.
.PARAMETER Property
    An optional property to test. It can be a path, such as Sku.Name.
.EXAMPLE
    AzDisk disk-data rg-prod
.EXAMPLE
    AzDisk disk-data rg-prod DiskSizeGB -BeGreaterThan 100
.EXAMPLE
    AzDisk disk-data rg-prod -NotExist
#>
function AzDisk {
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
        Invoke-AzureTest -Keyword AzDisk -Module Az.Compute -BoundParameters $PSBoundParameters -Path $ResourceGroupName, $Target -Parameters @{
            DiskName          = $Target
            ResourceGroupName = $ResourceGroupName
        }
    }
}
