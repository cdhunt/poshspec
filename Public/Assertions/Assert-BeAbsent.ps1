<#
.SYNOPSIS
    Tests that the pipeline did not supply an object.
.DESCRIPTION
    Use it through its alias, Should-BeAbsent, inside a Pester It block. $null does not count as an object.
.PARAMETER Actual
    The object to test. Normally piped.
.PARAMETER Because
    The reason, shown when the assertion fails.
.EXAMPLE
    Get-Service | Where-Object Name -eq Telnet | Should-BeAbsent
#>
function Assert-BeAbsent {
    [CmdletBinding()]
    param(
        [Parameter(ValueFromPipeline)]
        [AllowNull()]
        [object]$Actual,

        [string]$Because
    )
    end {
        $assert = New-ShouldAssertion -Caller $PSCmdlet -Actual $Actual -Buffer $Input -As None
        $objects = @(@($assert.Actual()) -ne $null)
        if ($objects.Count) {
            $names = @($objects | Select-Object -First 3 | ForEach-Object { "$_" }) -join ', '
            $assert.Fail('Expected the object not to exist,<because> but found <found>.', @{
                    found = $names; Because = $Because
                })
        }
    }
}
