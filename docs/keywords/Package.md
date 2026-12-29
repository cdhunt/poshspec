# Package

Tests that a program is installed, by its name.

- **Tests:** the uninstall registry keys of the computer and the current user
- **Needs:** Windows.

## Syntax

```text
Package <Target> [<Property>] [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `Name` | The display name of the program. Wildcards are allowed; the first match is used. |
| `Property` |  | An optional property to test: Name, Version, or any value of the uninstall registry key. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`.

## Examples

The program is installed.

```powershell
Package 'Microsoft Visual Studio Code'
```

A version of the program is installed.

```powershell
Package 'Microsoft Visual Studio Code' Version -Be 1.1.0
```

The program is not installed.

```powershell
Package NonExistentPackage -NotExist
```

## Notes

- Use the name as shown under Installed apps in Windows Settings. Wildcards are allowed, and only the first match is tested.
- Store apps, and NuGet and PowerShell packages, are not found.
- `-BeGreaterThan` and `-BeLessThan` compare a version as text, so 10.0 is less than 9.0.

To find a program with a regular expression, use [SoftwareProduct](SoftwareProduct.md).
