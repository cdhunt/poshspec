<#
.SYNOPSIS
    Tests that the piped object does not have a property.
.DESCRIPTION
    Use it through its alias, Should-NotHaveProperty, inside a Pester It block. It also passes when no object is piped.
.PARAMETER Path
    The property name or path.
.PARAMETER Actual
    The object to test. Normally piped.
.PARAMETER Because
    The reason, shown when the assertion fails.
.EXAMPLE
    Get-ItemProperty HKLM:\SOFTWARE\MyApp | Should-NotHaveProperty DebugMode
#>
function Assert-NotHaveProperty {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Path,

        [Parameter(ValueFromPipeline)]
        [AllowNull()]
        [object]$Actual,

        [string]$Because
    )
    end {
        $assert = New-ShouldAssertion -Caller $PSCmdlet -Actual $Actual -Buffer $Input -As None
        foreach ($object in @(@($assert.Actual()) -ne $null)) {
            $result = Resolve-PoshspecProperty -InputObject $object -Path $Path
            if ($result.Found) {
                $assert.Fail('Expected property <property> not to exist,<because> but it has the value <actual>.', @{
                        property = $Path; Actual = $result.Value; Because = $Because
                    })
                return
            }
        }
    }
}
