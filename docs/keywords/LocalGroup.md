# LocalGroup

Tests that a local group exists, or tests one of its properties.

- **Tests:** the `Win32_Group` CIM class
- **Needs:** Windows.

## Syntax

```text
LocalGroup <Target> [<Property>] [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `Name` | The name of the local group. |
| `Property` |  | An optional property of the group to test. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`.

## Examples

The group exists.

```powershell
LocalGroup Administrators
```

The group does not exist.

```powershell
LocalGroup BadGroup -NotExist
```

## Notes

Domain groups are not found.
