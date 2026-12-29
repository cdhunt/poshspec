<#
.SYNOPSIS
    Tests that the pipeline supplied an object.
.DESCRIPTION
    Use it through its alias, Should-BePresent, inside a Pester It block. $null does not count as an object.
.PARAMETER Actual
    The object to test. Normally piped.
.PARAMETER Because
    The reason, shown when the assertion fails.
.EXAMPLE
    Get-HotFix | Where-Object HotFixID -eq KB3116900 | Should-BePresent
#>
function Assert-BePresent {
    [CmdletBinding()]
    param(
        [Parameter(ValueFromPipeline)]
        [AllowNull()]
        [object]$Actual,

        [string]$Because
    )
    end {
        $assert = New-ShouldAssertion -Caller $PSCmdlet -Actual $Actual -Buffer $Input -As None
        if (-not @(@($assert.Actual()) -ne $null).Count) {
            $assert.Fail('Expected the object to exist,<because> but it was not found.', @{ Because = $Because })
        }
    }
}
