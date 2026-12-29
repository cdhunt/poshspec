# Registry

Tests that a registry key or value exists, or tests the data of a value.

- **Tests:** the output of `Get-Item` and `Get-ItemProperty`
- **Needs:** Windows.

## Syntax

```text
Registry <Target> [<Property>] [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `Path` | The path of the registry key. |
| `Property` |  | The name of a value in the key. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`.

## Examples

The key exists.

```powershell
Registry HKLM:\SOFTWARE\Microsoft\Rpc\ClientProtocols
```

The data of a value.

```powershell
Registry HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\ 'NV Domain' -Be mybiz.local
```

The key does not exist.

```powershell
Registry 'HKLM:\SOFTWARE\Callahan Auto\' -NotExist
```

The value does not exist.

```powershell
Registry HKLM:\SOFTWARE\MyApp DebugMode -NotExist
```

## Notes

The test name shows only the last part of the key.
