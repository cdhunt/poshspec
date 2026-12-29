<#
.SYNOPSIS
    Returns the keywords that a data file can use, as a table of names and commands.
.DESCRIPTION
    Only these can run from a data file, so that a file with data can never run another command. A plugin must be an
    installed module that requires poshspec.
#>
function Get-PoshspecKeyword([string[]]$Plugin) {
    $modules = @($ExecutionContext.SessionState.Module)
    foreach ($name in $Plugin) {
        # Import-Module also accepts a path, but a data file must not choose which file to run.
        if ($name -notmatch '^\w[\w.-]*$' -or $name -match '\.(psd1|psm1|ps1|dll)$') { throw "Plugins: '$name' is not the name of a module." }
        $module = Get-Module -Name $name | Select-Object -First 1
        if (-not $module) { $module = Get-Module -Name $name -ListAvailable | Sort-Object Version -Descending | Select-Object -First 1 }
        if (-not $module) { throw "Plugins: the module '$name' is not installed." }
        if ($module.RequiredModules.Name -notcontains 'poshspec') { throw "Plugins: the module '$name' is not a poshspec plugin, because it does not require poshspec." }
        $modules += Import-Module -ModuleInfo $module -Scope Global -PassThru -ErrorAction Stop
    }

    $keywords = @{}
    foreach ($module in $modules) {
        foreach ($command in $module.ExportedFunctions.get_Values()) {
            # Keywords have no dash. The assertions and other commands do.
            if ($command.Name -notlike '*-*') { $keywords[$command.Name] = $command }
        }
    }
    $keywords
}
