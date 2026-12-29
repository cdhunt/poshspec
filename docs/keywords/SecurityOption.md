# SecurityOption

Tests a security option in the local security policy.

- **Tests:** the output of `secedit.exe`
- **Needs:** Windows, run as Administrator.

## Syntax

```text
SecurityOption <Target> [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `Category` | The name of the security option. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan` and `-BeLessThan`. This keyword does not have `-NotExist`.

## Examples

The built-in administrator account is disabled.

```powershell
SecurityOption 'Accounts: Administrator account status' -Be Disabled
```

A number.

```powershell
SecurityOption 'Domain member: Maximum machine account password age' -Be 30
```

The option is not configured.

```powershell
SecurityOption 'Accounts: Block Microsoft accounts' -Be $null
```

One of a list of settings.

```powershell
SecurityOption 'Network access: Sharing and security model for local accounts' -Be 'Classic - Local users authenticate as themselves'
```

## Options

Test for the setting as listed here, not for the number in the registry. "Text or number" means the value you see in the Local Security Policy tool. An option that is not configured is `$null`.

| Target | Settings |
|---|---|
| `Accounts: Administrator account status` | `Disabled`, `Enabled` |
| `Accounts: Block Microsoft accounts` | `This policy is disabled`, `Users cant add Microsoft accounts`, `Users cant add or log on with Microsoft accounts` |
| `Accounts: Guest account status` | `Disabled`, `Enabled` |
| `Accounts: Limit local account use of blank passwords to console logon only` | `Disabled`, `Enabled` |
| `Accounts: Rename administrator account` | Text or number |
| `Accounts: Rename guest account` | Text or number |
| `Audit: Audit the access of global system objects` | `Disabled`, `Enabled` |
| `Audit: Audit the use of Backup and Restore privilege` | `Disabled`, `Enabled` |
| `Audit: Force audit policy subcategory settings Windows Vista or later to override audit policy category settings` | `Disabled`, `Enabled` |
| `Audit: Shut down system immediately if unable to log security audits` | `Disabled`, `Enabled` |
| `DCOM: Machine Access Restrictions in Security Descriptor Definition Language SDDL syntax` | Text or number |
| `DCOM: Machine Launch Restrictions in Security Descriptor Definition Language SDDL syntax` | Text or number |
| `Devices: Allow undock without having to log on` | `Disabled`, `Enabled` |
| `Devices: Allowed to format and eject removable media` | `Administrators`, `Administrators and Power Users`, `Administrators and Interactive Users` |
| `Devices: Prevent users from installing printer drivers` | `Disabled`, `Enabled` |
| `Devices: Restrict CD ROM access to locally logged on user only` | `Disabled`, `Enabled` |
| `Devices: Restrict floppy access to locally logged on user only` | `Disabled`, `Enabled` |
| `Domain controller: Allow server operators to schedule tasks` | `Disabled`, `Enabled` |
| `Domain controller: LDAP server signing requirements` | `None`, `Require Signing` |
| `Domain controller: Refuse machine account password changes` | `Disabled`, `Enabled` |
| `Domain member: Digitally encrypt or sign secure channel data always` | `Disabled`, `Enabled` |
| `Domain member: Digitally encrypt secure channel data when possible` | `Disabled`, `Enabled` |
| `Domain member: Digitally sign secure channel data when possible` | `Disabled`, `Enabled` |
| `Domain member: Disable machine account password changes` | `Disabled`, `Enabled` |
| `Domain member: Maximum machine account password age` | Text or number |
| `Domain member: Require strong Windows 2000 or later session key` | `Disabled`, `Enabled` |
| `Interactive logon: Display user information when the session is locked` | `User displayname, domain and user names`, `User display name only`, `Do not display user information` |
| `Interactive logon: Do not display last user name` | `Disabled`, `Enabled` |
| `Interactive logon: Do not require CTRL ALT DEL` | `Disabled`, `Enabled` |
| `Interactive logon: Machine account lockout threshold` | Text or number |
| `Interactive logon: Machine inactivity limit` | Text or number |
| `Interactive logon: Message text for users attempting to log on` | Text or number |
| `Interactive logon: Message title for users attempting to log on` | Text or number |
| `Interactive logon: Number of previous logons to cache in case domain controller is not available` | Text or number |
| `Interactive logon: Prompt user to change password before expiration` | Text or number |
| `Interactive logon: Require Domain Controller authentication to unlock workstation` | `Disabled`, `Enabled` |
| `Interactive logon: Require smart card` | `Disabled`, `Enabled` |
| `Interactive logon: Smart card removal behavior` | `No Action`, `Lock workstation`, `Force logoff`, `Disconnect if a remote Remote Desktop Services session` |
| `Microsoft network client: Digitally sign communications always` | `Disabled`, `Enabled` |
| `Microsoft network client: Digitally sign communications if server agrees` | `Disabled`, `Enabled` |
| `Microsoft network client: Send unencrypted password to third party SMB servers` | `Disabled`, `Enabled` |
| `Microsoft network server: Amount of idle time required before suspending session` | Text or number |
| `Microsoft network server: Attempt S4U2Self to obtain claim information` | `Default`, `Enabled`, `Disabled` |
| `Microsoft network server: Digitally sign communications always` | `Disabled`, `Enabled` |
| `Microsoft network server: Digitally sign communications if client agrees` | `Disabled`, `Enabled` |
| `Microsoft network server: Disconnect clients when logon hours expire` | `Disabled`, `Enabled` |
| `Microsoft network server: Server SPN target name validation level` | `Off`, `Accept if provided by client`, `Required from client` |
| `Network access: Allow anonymous SID Name translation` | `Disabled`, `Enabled` |
| `Network access: Do not allow anonymous enumeration of SAM accounts` | `Disabled`, `Enabled` |
| `Network access: Do not allow anonymous enumeration of SAM accounts and shares` | `Disabled`, `Enabled` |
| `Network access: Do not allow storage of passwords and credentials for network authentication` | `Disabled`, `Enabled` |
| `Network access: Let Everyone permissions apply to anonymous users` | `Disabled`, `Enabled` |
| `Network access: Named Pipes that can be accessed anonymously` | Text or number |
| `Network access: Remotely accessible registry paths` | Text or number |
| `Network access: Remotely accessible registry paths and subpaths` | Text or number |
| `Network access: Restrict anonymous access to Named Pipes and Shares` | `Disabled`, `Enabled` |
| `Network access: Restrict clients allowed to make remote calls to SAM` | Text or number |
| `Network access: Shares that can be accessed anonymously` | Text or number |
| `Network access: Sharing and security model for local accounts` | `Classic - Local users authenticate as themselves`, `Guest only - Local users authenticate as Guest` |
| `Network security: Allow Local System to use computer identity for NTLM` | `Disabled`, `Enabled` |
| `Network security: Allow LocalSystem NULL session fallback` | `Disabled`, `Enabled` |
| `Network Security: Allow PKU2U authentication requests to this computer to use online identities` | `Disabled`, `Enabled` |
| `Network security: Configure encryption types allowed for Kerberos` | `DES_CBC_CRC`, `AES256_HMAC_SHA1`, `DES_CBC_MD5`, `RC4_HMAC_MD5`, `AES128_HMAC_SHA1` |
| `Network security: Do not store LAN Manager hash value on next password change` | `Disabled`, `Enabled` |
| `Network security: Force logoff when logon hours expire` | `Disabled`, `Enabled` |
| `Network security: LAN Manager authentication level` | `Send LM & NTLM responses`, `Send LM & NTLM - use NTLMv2 session security if negotiated`, `Send NTLM responses only`, `Send NTLMv2 responses only`, `Send NTLMv2 responses only. Refuse LM`, `Send NTLMv2 responses only. Refuse LM & NTLM` |
| `Network security: LDAP client signing requirements` | `None`, `Negotiate Signing`, `Require Signing` |
| `Network security: Minimum session security for NTLM SSP based including secure RPC clients` | `Require NTLMv2 session security`, `Require 128-bit encryption`, `Both options checked` |
| `Network security: Minimum session security for NTLM SSP based including secure RPC servers` | `Require NTLMv2 session security`, `Require 128-bit encryption`, `Both options checked` |
| `Network security: Restrict NTLM Add remote server exceptions for NTLM authentication` | Text or number |
| `Network security: Restrict NTLM Add server exceptions in this domain` | Text or number |
| `Network Security: Restrict NTLM Incoming NTLM Traffic` | `Disabled`, `Enable auditing for domain accounts`, `Enable auditing for all accounts` |
| `Network Security: Restrict NTLM NTLM authentication in this domain` | `Disable`, `Enable for domain accounts to domain servers`, `Enable for domain accounts`, `Enable for domain servers`, `Enable all` |
| `Network Security: Restrict NTLM Outgoing NTLM traffic to remote servers` | `Allow all`, `Deny all domain accounts`, `Deny all accounts` |
| `Network Security: Restrict NTLM Audit Incoming NTLM Traffic` | `Disable`, `Deny for domain accounts to domain servers`, `Deny for domain accounts`, `Deny for domain servers`, `Deny all` |
| `Network Security: Restrict NTLM Audit NTLM authentication in this domain` | `Allow all`, `Audit all`, `Deny all` |
| `Recovery console: Allow automatic administrative logon` | `Disabled`, `Enabled` |
| `Recovery console: Allow floppy copy and access to all drives and folders` | `Disabled`, `Enabled` |
| `Shutdown: Allow system to be shut down without having to log on` | `Disabled`, `Enabled` |
| `Shutdown: Clear virtual memory pagefile` | `Disabled`, `Enabled` |
| `System cryptography: Force strong key protection for user keys stored on the computer` | `User input is not required when new keys are stored and used`, `User is prompted when the key is first used`, `User must enter a password each time they use a key` |
| `System cryptography: Use FIPS compliant algorithms for encryption hashing and signing` | `Disabled`, `Enabled` |
| `System objects: Require case insensitivity for non Windows subsystems` | `Disabled`, `Enabled` |
| `System objects: Strengthen default permissions of internal system objects eg Symbolic Links` | `Disabled`, `Enabled` |
| `System settings: Optional subsystems` | Text or number |
| `System settings: Use Certificate Rules on Windows Executables for Software Restriction Policies` | `Disabled`, `Enabled` |
| `User Account Control: Admin Approval Mode for the Built in Administrator account` | `Disabled`, `Enabled` |
| `User Account Control: Allow UIAccess applications to prompt for elevation without using the secure desktop` | `Disabled`, `Enabled` |
| `User Account Control: Behavior of the elevation prompt for administrators in Admin Approval Mode` | `Elevate without prompting`, `Prompt for credentials on the secure desktop`, `Prompt for consent on the secure desktop`, `Prompt for credentials`, `Prompt for consent`, `Prompt for consent for non-Windows binaries` |
| `User Account Control: Behavior of the elevation prompt for standard users` | `Automatically deny elevation request`, `Prompt for credentials on the secure desktop`, `Prompt for credentials` |
| `User Account Control: Detect application installations and prompt for elevation` | `Disabled`, `Enabled` |
| `User Account Control: Only elevate executables that are signed and validated` | `Disabled`, `Enabled` |
| `User Account Control: Only elevate UIAccess applications that are installed in secure locations` | `Disabled`, `Enabled` |
| `User Account Control: Run all administrators in Admin Approval Mode` | `Disabled`, `Enabled` |
| `User Account Control: Switch to the secure desktop when prompting for elevation` | `Disabled`, `Enabled` |
| `User Account Control: Virtualize file and registry write failures to per user locations` | `Disabled`, `Enabled` |
