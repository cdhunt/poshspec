# Firewall

Tests a Windows Firewall rule.

- **Tests:** the output of `Get-NetFirewallRule`
- **Needs:** Windows.

## Syntax

```text
Firewall <Target> [<Property>] [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `Name` | The display name of the firewall rule. |
| `Property` |  | The property of the rule to test. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`.

## Examples

The rule is enabled.

```powershell
Firewall putty.exe Enabled -Be $true
```

The rule allows traffic.

```powershell
Firewall putty.exe Action -Be Allow
```

The rule applies to private networks.

```powershell
Firewall putty.exe Profile -Be Private
```

## Notes

Several rules can share a display name, for example one for TCP and one for UDP. `-Be` must then hold for all of them.

## Properties

Only these properties can be tested:

- `Name`
- `DisplayName`
- `Description`
- `DisplayGroup`
- `Group`
- `Enabled`
- `Profile`
- `Direction`
- `Action`
- `EdgeTraversalPolicy`
- `LooseSourceMapping`
- `LocalOnlyMapping`
- `PrimaryStatus`
- `Status`
- `EnforcementStatus`
- `PolicyStoreSource`
- `PolicyStoreSourceType`
