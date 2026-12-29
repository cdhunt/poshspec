# AuditPolicy

Tests the setting of an audit policy subcategory in the local security policy.

- **Tests:** the output of `auditpol.exe`
- **Needs:** Windows, run as Administrator.

## Syntax

```text
AuditPolicy <Qualifier> <Target> [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Qualifier` | `Category` | The category of the audit policy. |
| `Target` | `Subcategory` | The subcategory of the audit policy. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan` and `-BeLessThan`. This keyword does not have `-NotExist`.

## Examples

Only successful events are audited.

```powershell
AuditPolicy System 'Security System Extension' -Be Success
```

Both successful and failed logons are audited.

```powershell
AuditPolicy Logon/Logoff Logon -Be 'Success and Failure'
```

Something is audited.

```powershell
AuditPolicy 'Account Management' 'User Account Management' -NotBe 'No Auditing'
```

## Settings

`Success`, `Failure`, `Success and Failure` or `No Auditing`. This is the text that `auditpol.exe` prints, so it is different on a version of Windows in another language.

## Categories

| Qualifier | Target |
|---|---|
| `System` | `Security State Change`, `Security System Extension`, `System Integrity`, `IPsec Driver`, `Other System Events` |
| `Logon/Logoff` | `Logon`, `Logoff`, `Account Lockout`, `IPsec Main Mode`, `IPsec Quick Mode`, `IPsec Extended Mode`, `Special Logon`, `Other Logon/Logoff Events`, `Network Policy Server`, `User / Device Claims`, `Group Membership` |
| `Object Access` | `File System`, `Registry`, `Kernel Object`, `SAM`, `Certification Services`, `Application Generated`, `Handle Manipulation`, `File Share`, `Filtering Platform Packet Drop`, `Filtering Platform Connection`, `Other Object Access Events`, `Detailed File Share`, `Removable Storage`, `Central Policy Staging` |
| `Privilege Use` | `Sensitive Privilege Use`, `Non Sensitive Privilege Use`, `Other Privilege Use Events` |
| `Detailed Tracking` | `Process Creation`, `Process Termination`, `DPAPI Activity`, `RPC Events`, `Plug and Play Events`, `Token Right Adjusted Events` |
| `Policy Change` | `Audit Policy Change`, `Authentication Policy Change`, `Authorization Policy Change`, `MPSSVC Rule-Level Policy Change`, `Filtering Platform Policy Change`, `Other Policy Change Events` |
| `Account Management` | `User Account Management`, `Computer Account Management`, `Security Group Management`, `Distribution Group Management`, `Application Group Management`, `Other Account Management Events` |
| `DS Access` | `Directory Service Access`, `Directory Service Changes`, `Directory Service Replication`, `Detailed Directory Service Replication` |
| `Account Logon` | `Credential Validation`, `Kerberos Service Ticket Operations`, `Other Account Logon Events`, `Kerberos Authentication Service` |
