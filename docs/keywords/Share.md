# Share

Tests that a file share exists, or tests one of its properties.

- **Tests:** the `Win32_Share` CIM class
- **Needs:** Windows.

## Syntax

```text
Share <Target> [<Property>] [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `Name` | The name of the share. |
| `Property` |  | An optional property of the share to test, such as Path. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`.

## Examples

The share exists.

```powershell
Share MyShare
```

An administrative share. Use quotes, because of the `$`.

```powershell
Share 'C$'
```

The folder that is shared.

```powershell
Share MyShare Path -Be D:\Shared
```

The share does not exist.

```powershell
Share BadShare -NotExist
```
