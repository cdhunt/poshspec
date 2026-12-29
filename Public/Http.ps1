<#
.SYNOPSIS
    Test a web service.
.DESCRIPTION
    Test a property of the response to a web request. Error statuses such as 404 can be tested like any other response.
    In PowerShell 7, BaseResponse is an HttpResponseMessage and the values in Headers are arrays of strings.

    Without an operator the test passes if the response has the property. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan and -BeLessThan. Add -Because to give a reason.
.PARAMETER Target
    The URI to request.
.PARAMETER Property
    The property of the response to test.
.EXAMPLE
    Http http://localhost StatusCode -Be 200
.EXAMPLE
    Http http://localhost RawContent -Match 'X-Powered-By: ASP.NET'
.EXAMPLE
    Http http://localhost RawContent -NotMatch 'X-Powered-By: Cobal'
#>
function Http {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('Uri')]
        [string]$Target,

        [Parameter(Mandatory, Position = 2)]
        [ValidateSet('BaseResponse', 'Content', 'Headers', 'RawContent', 'RawContentLength', 'RawContentStream', 'StatusCode', 'StatusDescription')]
        [string]$Property
    )
    dynamicparam { Get-PoshspecOperatorParameter }
    end {
        Invoke-PoshspecTest -Keyword Http -CrossPlatform -BoundParameters $PSBoundParameters -Getter {
            param($Bound)
            $ProgressPreference = 'SilentlyContinue'
            Invoke-WebRequest -Uri $Bound.Target -SkipHttpErrorCheck -ErrorAction Stop
        }
    }
}
