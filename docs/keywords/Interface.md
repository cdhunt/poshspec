# Interface

Tests a network adapter.

- **Tests:** the output of `Get-NetAdapter`
- **Needs:** Windows.

## Syntax

```text
Interface <Target> [<Property>] [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `Name` | The name of the network adapter. |
| `Property` |  | An optional property of the adapter to test. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`.

## Examples

The adapter exists.

```powershell
Interface Ethernet0
```

The adapter is connected.

```powershell
Interface Ethernet0 Status -Be Up
```

The speed of the connection.

```powershell
Interface Ethernet0 LinkSpeed -Be '1 Gbps'
```

The hardware address.

```powershell
Interface Ethernet0 MacAddress -Be 00-0C-29-F2-69-DD
```
