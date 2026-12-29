<#
.SYNOPSIS
    Test user rights assignments by user or by right.
.DESCRIPTION
    Test the rights that are assigned to an account (ByAccount), or the accounts that hold a right (ByRight).
    Must run as Administrator.

    Without an operator the test passes if a setting is returned. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan and -BeLessThan. Add -Because to give a reason.

    -Be with one value requires it to be the only one. -Be with a list compares item by item, in order.
    -Match needs one matching item, and -NotMatch needs none.
.PARAMETER Qualifier
    ByAccount to test the rights of an account, or ByRight to test the accounts that hold a right.
.PARAMETER Target
    The user right or account to test for. Possible user rights:
    - SeTrustedCredManAccessPrivilege      Access Credential Manager as a trusted caller
    - SeNetworkLogonRight                  Access this computer from the network
    - SeTcbPrivilege                       Act as part of the operating system
    - SeMachineAccountPrivilege            Add workstations to domain
    - SeIncreaseQuotaPrivilege             Adjust memory quotas for a process
    - SeInteractiveLogonRight              Allow log on locally
    - SeRemoteInteractiveLogonRight        Allow log on through Remote Desktop Services
    - SeBackupPrivilege                    Back up files and directories
    - SeChangeNotifyPrivilege              Bypass traverse checking
    - SeSystemtimePrivilege                Change the system time
    - SeTimeZonePrivilege                  Change the time zone
    - SeCreatePagefilePrivilege            Create a pagefile
    - SeCreateTokenPrivilege               Create a token object
    - SeCreateGlobalPrivilege              Create global objects
    - SeCreatePermanentPrivilege           Create permanent shared objects
    - SeCreateSymbolicLinkPrivilege        Create symbolic links
    - SeDebugPrivilege                     Debug programs
    - SeDenyNetworkLogonRight              Deny access this computer from the network
    - SeDenyBatchLogonRight                Deny log on as a batch job
    - SeDenyServiceLogonRight              Deny log on as a service
    - SeDenyInteractiveLogonRight          Deny log on locally
    - SeDenyRemoteInteractiveLogonRight    Deny log on through Remote Desktop Services
    - SeEnableDelegationPrivilege          Enable computer and user accounts to be trusted for delegation
    - SeRemoteShutdownPrivilege            Force shutdown from a remote system
    - SeAuditPrivilege                     Generate security audits
    - SeImpersonatePrivilege               Impersonate a client after authentication
    - SeIncreaseWorkingSetPrivilege        Increase a process working set
    - SeIncreaseBasePriorityPrivilege      Increase scheduling priority
    - SeLoadDriverPrivilege                Load and unload device drivers
    - SeLockMemoryPrivilege                Lock pages in memory
    - SeBatchLogonRight                    Log on as a batch job
    - SeServiceLogonRight                  Log on as a service
    - SeSecurityPrivilege                  Manage auditing and security log
    - SeRelabelPrivilege                   Modify an object label
    - SeSystemEnvironmentPrivilege         Modify firmware environment values
    - SeManageVolumePrivilege              Perform volume maintenance tasks
    - SeProfileSingleProcessPrivilege      Profile single process
    - SeSystemProfilePrivilege             Profile system performance
    - SeUnsolicitedInputPrivilege          "Read unsolicited input from a terminal device"
    - SeUndockPrivilege                    Remove computer from docking station
    - SeAssignPrimaryTokenPrivilege        Replace a process level token
    - SeRestorePrivilege                   Restore files and directories
    - SeShutdownPrivilege                  Shut down the system
    - SeSyncAgentPrivilege                 Synchronize directory service data
    - SeTakeOwnershipPrivilege             Take ownership of files or other objects
.EXAMPLE
    UserRightsAssignment ByRight SeNetworkLogonRight -Be 'BUILTIN\Users', 'BUILTIN\Administrators'
.EXAMPLE
    UserRightsAssignment ByAccount BUILTIN\Users -NotMatch SeServiceLogonRight
#>
function UserRightsAssignment {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [ValidateSet('ByRight', 'ByAccount')]
        [string]$Qualifier,

        [Parameter(Mandatory, Position = 2)]
        [Alias('Right')]
        [string]$Target
    )
    dynamicparam { Get-PoshspecOperatorParameter }
    end {
        Invoke-PoshspecTest -Keyword UserRightsAssignment -BoundParameters $PSBoundParameters -AsValue -Getter {
            param($Bound)
            if (-not (Test-RunAsAdmin)) { throw 'You must run as Administrator to test UserRightsAssignment.' }

            if ($Bound.Qualifier -eq 'ByRight') { (Get-AccountsWithUserRight -Right $Bound.Target).Account }
            else { (Get-UserRightsGrantedToAccount -Account $Bound.Target).Right }
        }
    }
}
