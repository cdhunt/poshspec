# Folder

Tests that a folder exists, or tests one of its properties.

- **Tests:** the output of `Get-Item`
- **Needs:** Windows or Linux.

## Syntax

```text
Folder <Target> [<Property>] [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `Path` | The path of the folder. |
| `Property` |  | An optional property of the folder to test. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`.

## Examples

The folder exists.

```powershell
Folder $env:ProgramData
```

The folder does not exist.

```powershell
Folder C:\badfolder -NotExist
```

## Notes

A file at this path also counts as existing. To make sure that it is a folder, test the property `PSIsContainer`: `Folder C:\inetpub PSIsContainer -Be $true`.
