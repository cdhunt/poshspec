# Volume

Tests a volume, by its drive letter or label.

- **Tests:** the output of `Get-Volume`, or `Get-PSDrive` on Linux
- **Needs:** Windows or Linux.

## Syntax

```text
Volume <Target> [<Property>] [operator] [-Because <reason>]
```

| Parameter | Alias | Description |
|---|---|---|
| `Target` | `Name` | The drive letter or file system label of the volume. On Linux, its path: /. |
| `Property` |  | The property of the volume to test. |

The [operators](../writing-tests.md#operators) are `-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan` and `-NotExist`.

## Examples

The volume is healthy.

```powershell
Volume C HealthStatus -Be Healthy
```

The file system.

```powershell
Volume C FileSystem -Be NTFS
```

The size of the allocation units.

```powershell
Volume D AllocationUnitSize -Be 64KB
```

A volume with this label has enough space.

```powershell
Volume MyFileSystemLabel SizeRemaining -BeGreaterThan 1GB
```

The root file system on Linux has enough space.

```powershell
Volume / SizeRemaining -BeGreaterThan 1GB
```

## Notes

On Linux, PowerShell only knows `/` and the temporary folder, and only `Size`, `SizeRemaining` and `Path` are available. The test fails for any other path, also with `-NotExist`.

## Properties

Only these properties can be tested:

- `AllocationUnitSize`
- `DedupMode`
- `DriveLetter`
- `DriveType`
- `FileSystem`
- `FileSystemLabel`
- `FileSystemType`
- `HealthStatus`
- `ObjectId`
- `OperationalStatus`
- `Path`
- `Size`
- `SizeRemaining`
