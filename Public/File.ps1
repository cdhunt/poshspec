<#
.SYNOPSIS
    Test a file.
.DESCRIPTION
    Test that a file exists, or test its contents line by line.

    Without an operator the test passes if the file exists. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The path of the file.
.PARAMETER Property
    An optional property of the file to test, such as Length. On Linux also UnixMode, User and Group.
.EXAMPLE
    File C:\inetpub\wwwroot\iisstart.htm
.EXAMPLE
    File C:\inetpub\wwwroot\iisstart.htm -ContentMatch 'text-align:center'
.EXAMPLE
    File C:\inetpub\wwwroot\iisstart.htm Length -BeGreaterThan 0
.EXAMPLE
    File C:\Temp\install.log -NotExist
.EXAMPLE
    File /etc/shadow UnixMode -Be '-rw-r-----'
#>
function File {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('Path')]
        [string]$Target,

        # Regular expression that at least one line must match.
        [Parameter(Mandatory, ParameterSetName = 'ContentMatch')]
        [string]$ContentMatch,

        # Regular expression that no line may match.
        [Parameter(Mandatory, ParameterSetName = 'NotContentMatch')]
        [string]$NotContentMatch,

        [Parameter(Position = 2)]
        [string]$Property
    )
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }
    end {
        $name = Split-Path -Path $Target -Leaf

        $pattern = if ($ContentMatch) { $ContentMatch } else { $NotContentMatch }
        if ($pattern) {
            if ($Property) { throw "File '$Target': -ContentMatch and -NotContentMatch cannot be combined with a property." }
            $bound = @{ Target = $Target; Because = $PSBoundParameters['Because'] }
            $bound[$(if ($ContentMatch) { 'Match' } else { 'NotMatch' })] = $pattern
            Invoke-PoshspecTest -Keyword 'File content of' -CrossPlatform -BoundParameters $bound -FriendlyName $name -AsValue -Getter {
                param($Bound)
                $file = Get-PoshspecItem -Path $Bound.Target
                Get-Content -LiteralPath $file.PSPath -ErrorAction Stop
            }
            return
        }

        Invoke-PoshspecTest -Keyword File -CrossPlatform -BoundParameters $PSBoundParameters -FriendlyName $name -Getter {
            param($Bound)
            Get-PoshspecItem -Path $Bound.Target
        }
    }
}
