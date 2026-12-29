<#
.SYNOPSIS
    Generates the test for an Azure keyword.
.PARAMETER Module
    The Az module that has the command. It is not a dependency, because nobody needs all of them.
.PARAMETER Parameters
    The parameters that find the resource.
.PARAMETER Path
    Shown in the test name, from the resource group to the resource.
.PARAMETER Getter
    Replaces the normal getter. It receives the bound parameters, and $Bound.Azure for Get-AzureResource.
#>
function Invoke-AzureTest {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Keyword,
        [Parameter(Mandatory)][string]$Module,
        [Parameter(Mandatory)][System.Collections.IDictionary]$BoundParameters,
        [Parameter(Mandatory)][hashtable]$Parameters,
        [Parameter(Mandatory)][string[]]$Path,
        [scriptblock]$Getter = { param($Bound) $azure = $Bound.Azure; Get-AzureResource @azure }
    )

    $bound = @{ Azure = @{ Command = "Get-$Keyword"; Module = $Module; Parameters = $Parameters } }
    foreach ($key in $BoundParameters.Keys) { $bound[$key] = $BoundParameters[$key] }
    Invoke-PoshspecTest -Keyword $Keyword -CrossPlatform -BoundParameters $bound -FriendlyName ($Path -join '/') -Getter $Getter
}
