<#
.SYNOPSIS
    Compares the piped value or values.
.DESCRIPTION
    Use it through its alias, Should-HaveValue, inside a Pester It block. Exactly one operator is required:
    -Be, -NotBe, -Match, -NotMatch, -BeGreaterThan or -BeLessThan.

    With several values, -Be, -BeGreaterThan and -BeLessThan must hold for all of them, -Match for at least one,
    and -NotBe and -NotMatch mean that none may be equal or match. -Be with a list compares item by item, in order.
.PARAMETER Actual
    The value to test. Normally piped.
.EXAMPLE
    Get-Content C:\app\app.config | Should-HaveValue -Match 'https://'
#>
function Assert-HaveValue {
    [CmdletBinding(DefaultParameterSetName = 'None')]
    param(
        [Parameter(ValueFromPipeline)]
        [AllowNull()]
        [object]$Actual
    )
    dynamicparam { Get-PoshspecOperatorParameter }
    end {
        $assert = New-ShouldAssertion -Caller $PSCmdlet -Actual $Actual -Buffer $Input -As None
        $values = @($assert.Actual())
        $operator = Get-PoshspecOperator -BoundParameters $PSBoundParameters
        if (-not $operator) { throw 'Should-HaveValue needs an operator, for example -Be or -Match.' }

        if (-not (Compare-PoshspecValue -Actual $values -Operator $operator.Name -Expected $operator.Expected)) {
            $assert.Fail("Expected value to $($operator.Phrase) <expected>,<because> but got <actual>.", @{
                    Expected = $operator.Expected
                    Actual   = $(if ($values.Count -eq 1) { $values[0] } elseif ($values.Count) { $values })
                    Because  = $PSBoundParameters['Because']
                })
        }
    }
}
