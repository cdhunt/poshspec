<#
.SYNOPSIS
    Tests that the piped object has a property, and optionally compares its value.
.DESCRIPTION
    Use it through its alias, Should-HaveProperty, inside a Pester It block. Without an operator the property only
    has to exist. The operators are -Be, -NotBe, -Match, -NotMatch, -BeGreaterThan and -BeLessThan.

    If no object is piped, or the property does not exist, the assertion always fails, also for -NotBe and -NotMatch.
.PARAMETER Path
    The property name, or a path such as ProcessModel.IdentityType or Applications["/"].Path.
.PARAMETER Actual
    The object to test. Normally piped.
.EXAMPLE
    Get-Service w32time | Should-HaveProperty Status -Be Running
.EXAMPLE
    Get-Volume C | Should-HaveProperty SizeRemaining -BeGreaterThan 1GB
#>
function Assert-HaveProperty {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 0)]
        [string]$Path,

        [Parameter(ValueFromPipeline)]
        [AllowNull()]
        [object]$Actual
    )
    dynamicparam { Get-PoshspecOperatorParameter }
    end {
        $assert = New-ShouldAssertion -Caller $PSCmdlet -Actual $Actual -Buffer $Input -As None
        $objects = @(@($assert.Actual()) -ne $null)
        $because = $PSBoundParameters['Because']

        if (-not $objects.Count) {
            $assert.Fail('Expected an object with property <property>,<because> but the object was not found.', @{
                    property = $Path; Because = $because
                })
            return
        }

        $values = [System.Collections.Generic.List[object]]::new()
        foreach ($object in $objects) {
            $result = Resolve-PoshspecProperty -InputObject $object -Path $Path
            if (-not $result.Found) {
                $hint = if ($Path -match '[(){}]') { 'Method calls and script blocks are not supported in a property path.' } else { '' }
                $assert.Fail('Expected property <property> to exist,<because> but it was not found.', @{
                        property = $Path; Because = $because; Hint = $hint
                    })
                return
            }
            if ($result.Value -is [System.Collections.IList]) { $values.AddRange([object[]]@($result.Value)) }
            else { $values.Add($result.Value) }
        }

        $operator = Get-PoshspecOperator -BoundParameters $PSBoundParameters
        if ($operator -and -not (Compare-PoshspecValue -Actual $values.ToArray() -Operator $operator.Name -Expected $operator.Expected)) {
            $assert.Fail("Expected property <property> to $($operator.Phrase) <expected>,<because> but got <actual>.", @{
                    property = $Path
                    Expected = $operator.Expected
                    Actual   = $(if ($values.Count -eq 1) { $values[0] } elseif ($values.Count) { $values.ToArray() })
                    Because  = $because
                })
        }
    }
}
