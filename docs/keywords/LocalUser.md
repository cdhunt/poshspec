# LocalUser

Tests that a local user exists, or tests one of its properties.

- **Tests:** the `Win32_UserAccount` CIM class
- **Needs:** Windows.

## Syntax

```text
LocalUser <Target> [<Property>] [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `Name` | The name of the local user. |
| `Property` |  | An optional property of the user to test. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`.

## Examples

The user exists.

```powershell
LocalUser Guest
```

The user is disabled.

```powershell
LocalUser Guest Disabled -Be $true
```

The user is enabled.

```powershell
LocalUser Administrator Disabled -Be $false
```

The user does not exist.

```powershell
LocalUser OldAdmin -NotExist
```

## Notes

Domain users are not found. A user that is disabled still exists, so test `Disabled` to make sure an account cannot be used.
