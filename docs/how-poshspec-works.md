# How poshspec works

poshspec does not run tests itself. Each keyword is a function that creates a Pester `It` block, and Pester runs that block later. This page follows one line from the spec to the result:

```powershell
Describe 'Time service' {
    Service w32time -Be Running
}
```

Pester goes through a spec in two phases:

| Phase | What happens to the line |
|---|---|
| Discovery | The keyword runs and registers a test. It does not touch the service. |
| Run | The registered `It` block gets the service and checks it. |

## Discovery: the keyword creates the test

1. **The keyword binds its parameters.** In [Service.ps1](https://github.com/cdhunt/poshspec/blob/main/Public/Service.ps1), `w32time` becomes `Target`. [Get-PoshspecOperatorParameter](https://github.com/cdhunt/poshspec/blob/main/Public/Plugin/Get-PoshspecOperatorParameter.ps1) adds the operators. Each operator has its own parameter set, so PowerShell itself rejects a test with two of them.
2. **The keyword calls `Invoke-PoshspecTest`**, with its name, the bound parameters, a default property (`Status`) and a getter. The getter is the script block that gets the service. It does not run yet.
3. **[Invoke-PoshspecTest](https://github.com/cdhunt/poshspec/blob/main/Public/Plugin/Invoke-PoshspecTest.ps1) prepares the test.**
   - It finds the operator, and uses `Status` because the line names no property.
   - It throws an error for a `{ Should ... }` block of version 2, and for an operator without a property to compare.
   - It makes the name of the test: `Service property 'Status' for 'w32time' should be 'Running'`. It escapes `<` and `>`, because Pester evaluates them as code.
4. **It registers the `It` block.** The code of the block is always the same. Everything that varies is in one object, which goes in through `-ForEach`. That is how Pester carries data from discovery to the run.

## Run: Pester executes the test

### 1. The getter gets the resource

Here that is `Get-Service -Name w32time -ErrorAction Stop`.

- If the error is "not found", the getter returns nothing: the resource is absent.
- Any other error fails the test, for example when access is denied or a command is missing. Otherwise `-NotExist` could pass for the wrong reason.
- On Linux, a keyword that only supports Windows fails for the same reason.

### 2. The `It` block chooses the assertion

The first row that fits is used. The example uses `Should-HaveProperty`.

| Test | Assertion |
|---|---|
| The keyword has an assertion of its own, as in some plugins | That assertion |
| The getter returns plain values and there is an operator, such as `File` with `-ContentMatch` | `Should-HaveValue` |
| A property with `-NotExist` | `Should-NotHaveProperty` |
| A property | `Should-HaveProperty` |
| `-NotExist` | `Should-BeAbsent` |
| Anything else | `Should-BePresent` |

### 3. The assertion checks the value

[Should-HaveProperty](https://github.com/cdhunt/poshspec/blob/main/Public/Assertions/Assert-HaveProperty.ps1) fails if there is no object. It reads the property with [Resolve-PoshspecProperty](https://github.com/cdhunt/poshspec/blob/main/Private/Resolve-PoshspecProperty.ps1), which follows a path such as `ProcessModel.IdentityType` without running it as code. Then [Compare-PoshspecValue](https://github.com/cdhunt/poshspec/blob/main/Private/Compare-PoshspecValue.ps1) applies the operator.

### 4. Pester records the result

If the value is wrong, the assertion fails through `New-ShouldAssertion` of Pester, with a message such as "Expected property 'Status' to be 'Running', but got Stopped." If nothing throws an error, the test passes.

## Data files

[Data files](data-files.md) add a step before this:

1. [Invoke-Poshspec](https://github.com/cdhunt/poshspec/blob/main/Public/DataFile/Invoke-Poshspec.ps1) makes a Pester container for each file.
2. During discovery, [Add-PoshspecGroup](https://github.com/cdhunt/poshspec/blob/main/Private/DataFile/Add-PoshspecGroup.ps1) creates the `Describe` block and calls the keyword of each test. From there, everything is the same.

Mistakes in a file are collected and shown together, and they fail the whole file.

## What this means for your specs

- **Arguments are evaluated during discovery.** A variable that you set in `BeforeAll` does not have a value yet when a keyword uses it as an argument. Set it in `BeforeDiscovery`, or directly in the script.
- **The resource is read during the run.** The test sees its state at that moment, including anything that `BeforeAll` changed.
- **`-NotExist` with a property also passes when the whole resource is missing**, because a missing resource does not have the property either.

To use this in your own module, see [Create a plugin](create-a-plugin.md).
