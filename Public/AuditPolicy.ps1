<#
.SYNOPSIS
    Test an audit policy.
.DESCRIPTION
    Test the setting of an audit policy subcategory. Must run as Administrator.

    Without an operator the test passes if a setting is returned. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan and -BeLessThan. Add -Because to give a reason.
.PARAMETER Qualifier
    The category of the audit policy.
.PARAMETER Target
    The subcategory of the audit policy.
.EXAMPLE
    AuditPolicy System 'Security System Extension' -Be Success
.EXAMPLE
    AuditPolicy Logon/Logoff Logon -Be 'Success and Failure'
.EXAMPLE
    AuditPolicy 'Account Management' 'User Account Management' -NotBe 'No Auditing'
#>
function AuditPolicy {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('Category')]
        [ValidateSet(
            "System",
            "Logon/Logoff",
            "Object Access",
            "Privilege Use",
            "Detailed Tracking",
            "Policy Change",
            "Account Management",
            "DS Access",
            "Account Logon"
        )]
        [string]$Qualifier,

        [Parameter(Mandatory, Position = 2)]
        [Alias('Subcategory')]
        [ValidateSet(
            "Security System Extension",
            "System Integrity",
            "IPsec Driver",
            "Other System Events",
            "Security State Change",
            "Logon",
            "Logoff",
            "Account Lockout",
            "IPsec Main Mode",
            "IPsec Quick Mode",
            "IPsec Extended Mode",
            "Special Logon",
            "Other Logon/Logoff Events",
            "Network Policy Server",
            "User / Device Claims",
            "Group Membership",
            "File System",
            "Registry",
            "Kernel Object",
            "SAM",
            "Certification Services",
            "Application Generated",
            "Handle Manipulation",
            "File Share",
            "Filtering Platform Packet Drop",
            "Filtering Platform Connection",
            "Other Object Access Events",
            "Detailed File Share",
            "Removable Storage",
            "Central Policy Staging",
            "Sensitive Privilege Use",
            "Non Sensitive Privilege Use",
            "Other Privilege Use Events",
            "Process Termination",
            "DPAPI Activity",
            "RPC Events",
            "Plug and Play Events",
            "Token Right Adjusted Events",
            "Process Creation",
            "Audit Policy Change",
            "Authentication Policy Change",
            "Authorization Policy Change",
            "MPSSVC Rule-Level Policy Change",
            "Filtering Platform Policy Change",
            "Other Policy Change Events",
            "User Account Management",
            "Computer Account Management",
            "Security Group Management",
            "Distribution Group Management",
            "Application Group Management",
            "Other Account Management Events",
            "Directory Service Changes",
            "Directory Service Replication",
            "Detailed Directory Service Replication",
            "Directory Service Access",
            "Kerberos Service Ticket Operations",
            "Other Account Logon Events",
            "Kerberos Authentication Service",
            "Credential Validation"
        )]
        [string]$Target
    )
    dynamicparam { Get-PoshspecOperatorParameter }
    end {
        Invoke-PoshspecTest -Keyword AuditPolicy -BoundParameters $PSBoundParameters -AsValue -Getter {
            param($Bound)
            Get-PoshspecAuditPolicy -Category $Bound.Qualifier -Subcategory $Bound.Target
        }
    }
}
