<#
.SYNOPSIS
    Creates the Describe block for a group of a data file, with everything in it.
.PARAMETER Group
    The table with Describe, Tags and Tests.
.PARAMETER Keyword
    The keywords that can be used, from Get-PoshspecKeyword.
.PARAMETER Problem
    Receives a message for every mistake. Collecting them shows all mistakes in a file at once.
.PARAMETER Location
    The number of the group in the file, such as "3.1". Empty for the top of the file.
#>
function Add-PoshspecGroup {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][System.Collections.IDictionary]$Group,
        [Parameter(Mandatory)][hashtable]$Keyword,
        [Parameter(Mandatory)][AllowEmptyCollection()][System.Collections.Generic.List[string]]$Problem,
        [string]$Location
    )

    $where = if ($Location) { "test ${Location}: " } else { '' }
    $known = @('Describe', 'Tags', 'Tests') + @(if (-not $Location) { 'Plugins' })
    foreach ($field in $Group.get_Keys()) {
        if ($field -notin $known) { $Problem.Add("${where}a group has no field '$field'. Use $($known -join ', ').") }
    }
    if ($Group['Describe'] -isnot [string] -or -not $Group['Describe'].Trim()) {
        $Problem.Add("${where}a group needs a name in Describe.")
        return
    }
    if ($Group['Tests'] -isnot [array] -or -not $Group['Tests'].Count) {
        $Problem.Add("${where}Tests must be a list with at least one test.")
        return
    }

    # Pester evaluates <...> in a name as code unless it is escaped.
    $describe = @{ Name = $Group['Describe'] -replace '([<>])', '`$1' }
    $tags = @($Group['Tags'] | Where-Object { "$_" })
    if ($tags) { $describe.Tag = [string[]]$tags }

    Describe @describe {
        $number = 0
        foreach ($test in $Group['Tests']) {
            $number++
            $position = if ($Location) { "$Location.$number" } else { "$number" }
            if ($test -isnot [System.Collections.IDictionary]) {
                $Problem.Add("test ${position}: expected a keyword with its target, such as 'Service: w32time', but found '$test'.")
            }
            elseif ($test.Contains('Tests') -or $test.Contains('Describe')) {
                Add-PoshspecGroup -Group $test -Keyword $Keyword -Problem $Problem -Location $position
            }
            else {
                try { Add-PoshspecDataTest -Test $test -Keyword $Keyword }
                catch { $Problem.Add("test ${position}: $($_.Exception.Message)") }
            }
        }
    }
}

# Calls the keyword for one test of a data file.
function Add-PoshspecDataTest([System.Collections.IDictionary]$Test, [hashtable]$Keyword) {
    $fields = @($Test.get_Keys())
    $found = @($fields | Where-Object { $Keyword.ContainsKey($_) })
    if (-not $found) { throw "there is no keyword in '$($fields -join ', ')'. Check the spelling, and that Plugins has the module of the keyword." }
    if ($found.Count -gt 1) { throw "a test can have one keyword, but this has $($found -join ' and ')." }
    $command = $Keyword[$found[0]]
    $name = $command.Name

    $hidden = [System.Management.Automation.Cmdlet]::CommonParameters + [System.Management.Automation.Cmdlet]::OptionalCommonParameters
    $parameters = @($command.Parameters.get_Values() | Where-Object Name -NotIn $hidden)
    $arguments = @{}
    foreach ($field in $fields) {
        $value = $Test[$field]
        $parameter = if ($field -eq $name) { $command.Parameters['Target'] }
                     else { $parameters | Where-Object { $_.Name -eq $field -or $_.Aliases -contains $field } }
        if (-not $parameter) { throw "$name has no field '$field'. Use $(($parameters | Where-Object Name -NE Target | ForEach-Object { Format-PoshspecParameter $_ }) -join ', ')." }
        if ($arguments.ContainsKey($parameter.Name)) { throw "$name has two values for $($parameter.Name)." }
        # PowerShell would turn these into text without an error.
        if ($parameter.ParameterType -eq [string] -and ($null -eq $value -or $value -is [array] -or $value -is [System.Collections.IDictionary])) {
            throw "$name needs one value for '$field'."
        }
        if ($value -is [System.Collections.IDictionary]) { throw "$name cannot use a table for '$field'." }
        $arguments[$parameter.Name] = $value
    }

    # PowerShell would ask for these at the prompt.
    foreach ($parameter in $parameters) {
        $always = $parameter.ParameterSets['__AllParameterSets']
        if ($always.IsMandatory -and -not $arguments.ContainsKey($parameter.Name)) { throw "$name also needs $(Format-PoshspecParameter $parameter)." }
    }

    try { & $command @arguments }
    catch [System.Management.Automation.ParameterBindingException] {
        if ($_.FullyQualifiedErrorId -like 'AmbiguousParameterSet*') { throw "$name can have only one operator, but this has $($fields -ne $found[0] -join ', ')." }
        throw "${name}: $($_.Exception.Message)"
    }
}

# The name of a field for a message, with its other name: Port (or Qualifier).
function Format-PoshspecParameter([System.Management.Automation.ParameterMetadata]$Parameter) {
    if ($Parameter.Aliases) { "$($Parameter.Aliases[0]) (or $($Parameter.Name))" } else { $Parameter.Name }
}
