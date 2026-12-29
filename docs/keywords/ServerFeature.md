# ServerFeature

Tests that a Windows Server role or feature is installed, or tests one of its properties.

- **Tests:** the output of `Get-WindowsFeature`
- **Needs:** Windows Server. On other editions of Windows the test fails.

## Syntax

```text
ServerFeature <Target> [<Property>] [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` |  | The name of the Windows feature. |
| `Property` |  | The property to test. Defaults to Installed. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`.

## Examples

The feature is installed.

```powershell
ServerFeature Web-Server
```

The feature is not installed.

```powershell
ServerFeature Telnet-Client -NotExist
```

The feature is not installed, but its files are available.

```powershell
ServerFeature Remote-Access InstallState -Be Available
```

## Notes

Without an operator, or with `-NotExist`, the keyword tests whether the feature is installed, not whether Windows knows it.

## Properties

Only these properties can be tested:

- `BestPracticesModelId`
- `DependsOn`
- `Depth`
- `DisplayName`
- `FeatureType`
- `Installed`
- `InstallState`
- `Name`
- `Notification`
- `Parent`
- `Path`
- `ServerComponentDescriptor`
- `SubFeatures`
- `SystemService`
