<#
.SYNOPSIS
    Creates the comparison parameters shared by the keywords and the value assertions.
.DESCRIPTION
    Meant to be called from a dynamicparam block. Every operator gets its own parameter set, so PowerShell
    itself rejects a call that combines two of them.
.PARAMETER NotExist
    Also add the -NotExist switch. Used by keywords for resources that can be absent.
.EXAMPLE
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }

    Adds the operators to a keyword.
#>
function Get-PoshspecOperatorParameter {
    [CmdletBinding()]
    [OutputType([System.Management.Automation.RuntimeDefinedParameterDictionary])]
    param(
        [switch]$NotExist
    )

    $operators = [ordered]@{
        Be            = [object]
        NotBe         = [object]
        Match         = [string]
        NotMatch      = [string]
        BeGreaterThan = [object]
        BeLessThan    = [object]
    }
    if ($NotExist) {
        $operators['NotExist'] = [switch]
    }

    $dictionary = [System.Management.Automation.RuntimeDefinedParameterDictionary]::new()

    foreach ($name in $operators.Keys) {
        $attributes = [System.Collections.ObjectModel.Collection[System.Attribute]]::new()
        $attributes.Add([System.Management.Automation.ParameterAttribute]@{ Mandatory = $true; ParameterSetName = $name })
        if ($name -in 'Be', 'NotBe') {
            # Comparing with $null, '' and @() is legitimate, but a mandatory parameter rejects them by default.
            $attributes.Add([System.Management.Automation.AllowNullAttribute]::new())
            $attributes.Add([System.Management.Automation.AllowEmptyStringAttribute]::new())
            $attributes.Add([System.Management.Automation.AllowEmptyCollectionAttribute]::new())
        }
        $dictionary.Add($name, [System.Management.Automation.RuntimeDefinedParameter]::new($name, $operators[$name], $attributes))
    }

    $because = [System.Collections.ObjectModel.Collection[System.Attribute]]::new()
    $because.Add([System.Management.Automation.ParameterAttribute]::new())
    $dictionary.Add('Because', [System.Management.Automation.RuntimeDefinedParameter]::new('Because', [string], $because))

    $dictionary
}
