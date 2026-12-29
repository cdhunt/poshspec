# Hotfix

Tests that a Windows hotfix is installed.

- **Tests:** the output of `Get-HotFix`
- **Needs:** Windows.

## Syntax

```text
Hotfix <Target> [<Property>] [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `Id` | The hotfix ID, for example KB1112233. |
| `Property` |  | An optional property of the hotfix to test. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`.

## Examples

The hotfix is installed.

```powershell
Hotfix KB3116900
```

The hotfix is not installed.

```powershell
Hotfix KB1112233 -NotExist
```
