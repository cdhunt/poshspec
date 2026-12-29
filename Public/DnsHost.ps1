<#
.SYNOPSIS
    Test DNS resolution of a host.
.DESCRIPTION
    Test that a host name resolves in DNS. The hosts file is not used.

    Without an operator the test passes if the name resolves. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The host name to resolve.
.PARAMETER Property
    An optional property of the DNS records to test.
.EXAMPLE
    DnsHost www.google.com
.EXAMPLE
    DnsHost nonexistenthost.mymadeupdomain.tld -NotExist
#>
function DnsHost {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('Name')]
        [string]$Target,

        [Parameter(Position = 2)]
        [string]$Property
    )
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }
    end {
        Invoke-PoshspecTest -Keyword DnsHost -BoundParameters $PSBoundParameters -NotFoundId '^DNS_ERROR_RCODE_NAME_ERROR|^DNS_INFO_NO_RECORDS' -Getter {
            param($Bound)
            Resolve-DnsName -Name $Bound.Target -DnsOnly -NoHostsFile -ErrorAction Stop
        }
    }
}
