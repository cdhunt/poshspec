# Create a keyword

This is about adding a keyword to poshspec itself. To make your own module with keywords, see [Create a plugin](create-a-plugin.md).

This example adds a keyword for scheduled tasks.

## 1. Write the function

Create a file in `Public` with the name of the keyword, `ScheduledTask.ps1`:

```powershell
<#
.SYNOPSIS
    Test a scheduled task.
.DESCRIPTION
    Test that a scheduled task exists, or test one of its properties. An operator without a property tests State.
.PARAMETER Target
    The name of the scheduled task.
.PARAMETER Property
    The property to test. Defaults to State.
.EXAMPLE
    ScheduledTask Backup -Be Ready
#>
function ScheduledTask {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('Name')]
        [string]$Target,

        [Parameter(Position = 2)]
        [string]$Property
    )
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }
    end {
        Invoke-PoshspecTest -Keyword ScheduledTask -BoundParameters $PSBoundParameters -DefaultProperty State -Getter {
            param($Bound)
            Get-ScheduledTask -TaskName $Bound.Target -ErrorAction Stop
        }
    }
}
```

- **`Target`** is the name of the thing to test. **`Property`** is optional. Use **`Qualifier`** if you need one more value to find the target, like the port number in `TcpPort`.
- **`dynamicparam`** adds the operators. Leave out `-NotExist` if the target cannot be absent, as in `Http`.
- **`Invoke-PoshspecTest`** makes the test name and the Pester `It` block. You do not call `It` or an assertion yourself.

Do not use a name that PowerShell reserves, such as `Process`.

## 2. Write a good getter

The getter is the script block that returns the object to test. It runs when Pester runs the test, and gets all parameters in `$Bound`.

- Use `-ErrorAction Stop`. PoshSpec sees an "object not found" error as a missing target. Any other error fails the test.
- Do not hide errors with `SilentlyContinue`. If access is denied, `-NotExist` would pass.
- Do not build code from strings. Pass the values as parameters.
- Put a getter that is more than a few lines in its own file in `Private/Getters`.

`Invoke-PoshspecTest` has some more options:

| Parameter | Use it when |
|---|---|
| `-DefaultProperty` | an operator without a property should test this one |
| `-FriendlyName` | the target is long, and the test name should show something shorter |
| `-NotFoundId` | the command reports a missing target with a different error |
| `-AsValue` | the getter returns text or numbers, not an object with properties |
| `-CrossPlatform` | the keyword also works on Linux |

## 3. Add it to the module

1. Add the name to `FunctionsToExport` in `poshspec.psd1`.
2. Add an entry to `Tests/KeywordCases.ps1`. The comment at the top explains the fields.
3. If a GitHub runner can test it for real, add it to a file in `Tests/Integration`. Prepare what it needs in `Initialize-Runner.ps1`.
4. Add a page in `docs/keywords`, and add it to the table in `docs/README.md`.
5. Add a line to `CHANGELOG.md`.

## 4. Test it

```powershell
./Build.ps1 -Task Test
```

This fails if you forgot the export, the entry in `KeywordCases.ps1`, the help or the documentation. It also checks that the examples in the documentation are valid. GitHub Actions runs the same tests, and those in `Tests/Integration`, on every push.
