<#
.SYNOPSIS
    Test a virtual machine in Azure.
.DESCRIPTION
    Test that a virtual machine exists, or test a property of the output of Get-AzVM. The extra property PowerState is
    the state shown in the Azure portal, such as 'VM running' or 'VM deallocated'. Needs the module Az.Compute.

    Without an operator the test passes if the virtual machine, or the property, exists. The operators are -Be, -NotBe,
    -Match, -NotMatch, -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the virtual machine.
.PARAMETER ResourceGroupName
    The resource group of the virtual machine.
.PARAMETER Property
    An optional property to test. It can be a path, such as HardwareProfile.VmSize.
.EXAMPLE
    AzVM web01 rg-prod
.EXAMPLE
    AzVM web01 rg-prod PowerState -Be 'VM running'
.EXAMPLE
    AzVM web01 rg-prod HardwareProfile.VmSize -Be Standard_D2s_v5
#>
function AzVM {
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
        Invoke-AzureTest -Keyword AzVM -Module Az.Compute -BoundParameters $PSBoundParameters -Path $ResourceGroupName, $Target -Parameters @{
            Name              = $Target
            ResourceGroupName = $ResourceGroupName
        } -Getter {
            param($Bound)
            $azure = $Bound.Azure
            if ($Bound.Property -ne 'PowerState') { return Get-AzureResource @azure }

            # The power state is only in the output for -Status, which has none of the other properties.
            $azure.Parameters.Status = $true
            foreach ($view in Get-AzureResource @azure) {
                [PSCustomObject]@{ PowerState = ($view.Statuses | Where-Object Code -Like 'PowerState/*').DisplayStatus }
            }
        }
    }
}
