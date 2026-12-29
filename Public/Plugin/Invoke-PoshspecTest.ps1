<#
.SYNOPSIS
    Generates the Pester 'It' block for a keyword.
.DESCRIPTION
    Every keyword calls this, including the keywords of plugin modules. See docs/create-a-plugin.md.

    The generated test gets the object with the Getter and pipes it to one of the poshspec assertions.
    The It block is fixed code. Everything that varies is passed to it as data through -ForEach.
.PARAMETER Keyword
    Keyword name, used at the start of the test name.
.PARAMETER BoundParameters
    The keyword's $PSBoundParameters. Target, Property, Qualifier and the operators are read from it.
.PARAMETER Getter
    Script block that returns the object to test. It receives the bound parameters as one hashtable. An
    "object not found" error means the resource is absent; any other error fails the test.
.PARAMETER DefaultProperty
    Property to compare when an operator is used without a property.
.PARAMETER FriendlyName
    Shown in the test name instead of Target.
.PARAMETER NotFoundId
    Regular expression for extra FullyQualifiedErrorIds that also mean "not found".
.PARAMETER AsValue
    The Getter returns plain values, not an object with properties. All its errors then fail the test.
.PARAMETER CrossPlatform
    The keyword also works on Linux. Without this switch the test fails there, because a Getter that finds nothing on
    the wrong platform would make -NotExist pass.
.PARAMETER Assertion
    Script block that replaces the poshspec assertions, for a keyword with an assertion of its own. The objects from the
    Getter are in $input, and the bound parameters are the argument.
.PARAMETER Expectation
    With Assertion: the end of the test name, after "should". For example: be newer than 7 days.
.EXAMPLE
    Invoke-PoshspecTest -Keyword Job -BoundParameters $PSBoundParameters -Getter { param($Bound) Get-Job $Bound.Target -ErrorAction Stop }

    Used in the function Job of a plugin, this makes "Job backup State -Be Completed" work.
#>
function Invoke-PoshspecTest {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$Keyword,

        [Parameter(Mandatory)]
        [System.Collections.IDictionary]$BoundParameters,

        [Parameter(Mandatory)]
        [scriptblock]$Getter,

        [string]$DefaultProperty,

        [string]$FriendlyName,

        [string]$NotFoundId,

        [switch]$AsValue,

        [switch]$CrossPlatform,

        [scriptblock]$Assertion,

        [string]$Expectation
    )

    if ($Assertion -and -not $Expectation) { throw "${Keyword}: -Assertion needs an -Expectation for the test name." }

    $arguments = @{}
    foreach ($key in $BoundParameters.Keys) { $arguments[$key] = $BoundParameters[$key] }

    if ($arguments['Property'] -match '^\s*Should\b') {
        throw "$Keyword '$($arguments.Target)': poshspec 3 no longer accepts a { Should ... } block. " +
            "Use an operator parameter instead, for example: Service w32time Status -Be Running"
    }

    $operator = Get-PoshspecOperator -BoundParameters $arguments
    $notExist = [bool]$arguments['NotExist']
    $property = $arguments['Property']
    if (-not $property -and $operator) { $property = $DefaultProperty }
    if ($operator -and -not $property -and -not $AsValue -and -not $Assertion) {
        throw "$Keyword '$($arguments.Target)': -$($operator.Name) needs a property to compare."
    }

    # Test name
    if (-not $FriendlyName) { $FriendlyName = $arguments['Target'] }
    $subject = "'$FriendlyName'"
    if ($property) {
        $subject = "property '$property' for $subject"
        if ($arguments['Qualifier']) { $subject += " at '$($arguments.Qualifier)'" }
    }
    $outcome = if ($Assertion) { $Expectation }
               elseif ($operator) { "$($operator.Phrase) $(Format-PoshspecValue $operator.Expected)" }
               elseif ($notExist) { 'not exist' }
               else { 'exist' }
    # Pester evaluates <...> in a test name as code unless it is escaped.
    $name = "$Keyword $subject should $outcome" -replace '([<>])', '`$1'

    $test = [PSCustomObject]@{
        Keyword    = $Keyword
        Supported  = $IsWindows -or $CrossPlatform
        Getter     = $Getter
        Arguments  = $arguments
        Property   = $property
        Operator   = $operator
        NotExist   = $notExist
        NotFoundId = $NotFoundId
        AsValue    = [bool]$AsValue
        Assertion  = $Assertion
        Because    = $arguments['Because']
    }

    It -Name $name -ForEach @(@{ PoshspecTest = $test }) -Test {
        $comparison = @{}
        if ($PoshspecTest.Operator) { $comparison[$PoshspecTest.Operator.Name] = $PoshspecTest.Operator.Expected }
        if ($PoshspecTest.Because) { $comparison['Because'] = $PoshspecTest.Because }

        $resource = @(Get-PoshspecResource -Test $PoshspecTest)

        if ($PoshspecTest.Assertion) {
            $resource | & $PoshspecTest.Assertion $PoshspecTest.Arguments
        }
        elseif ($PoshspecTest.AsValue -and $PoshspecTest.Operator) {
            $resource | Should-HaveValue @comparison
        }
        elseif ($PoshspecTest.Property -and $PoshspecTest.NotExist) {
            $resource | Should-NotHaveProperty $PoshspecTest.Property @comparison
        }
        elseif ($PoshspecTest.Property) {
            $resource | Should-HaveProperty $PoshspecTest.Property @comparison
        }
        elseif ($PoshspecTest.NotExist) {
            $resource | Should-BeAbsent @comparison
        }
        else {
            $resource | Should-BePresent @comparison
        }
    }
}

# Runs the getter of a generated test, turning "not found" errors into no output.
function Get-PoshspecResource {
    [CmdletBinding()]
    param([Parameter(Mandatory)][object]$Test)

    if (-not $Test.Supported) { throw "$($Test.Keyword) is only supported on Windows." }

    try {
        & $Test.Getter $Test.Arguments
    }
    catch {
        # A missing command is also reported as ObjectNotFound, but says nothing about the resource.
        $isNotFound = $_.Exception -isnot [System.Management.Automation.CommandNotFoundException] -and (
            $_.CategoryInfo.Category -eq 'ObjectNotFound' -or
            ($Test.NotFoundId -and $_.FullyQualifiedErrorId -match $Test.NotFoundId)
        )
        if ($Test.AsValue -or -not $isNotFound) { throw }
    }
}

# Formats an expected value for a test name.
function Format-PoshspecValue($Value) {
    if ($null -eq $Value) { '$null' }
    elseif ($Value -is [bool]) { "`$$Value" }
    elseif ($Value -is [System.Collections.IList]) { '@(' + (@(foreach ($item in $Value) { Format-PoshspecValue $item }) -join ', ') + ')' }
    else { "'$Value'" }
}
