# Finds data files, and returns their full paths. Accepts wildcards.
function Resolve-PoshspecDataFile([string[]]$Path) {
    foreach ($item in $Path) {
        # A name that contains brackets can be a real file.
        $files = @(if (Test-Path -LiteralPath $item) { Convert-Path -LiteralPath $item } else { Convert-Path -Path $item -ErrorAction Ignore })
        if (-not $files) { throw "There is no data file '$item'." }
        foreach ($file in $files) {
            if (Test-Path -LiteralPath $file -PathType Container) { throw "'$file' is a folder. Use '$(Join-Path $file '*.yaml')' for all YAML files in it." }
            if ([IO.Path]::GetExtension($file) -notin '.yaml', '.yml', '.toml', '.json', '.psd1') {
                throw "'$file' is not a data file. The extension must be .yaml, .yml, .toml, .json or .psd1."
            }
            $file
        }
    }
}

# Reads a data file with the module Import-ConfigData. That is not a required module, because specs in PowerShell do
# not need it.
function Import-PoshspecData([string]$File) {
    try {
        # The first version that keeps the structure of TOML files.
        $module = Import-Module Import-ConfigData -MinimumVersion 0.2.1.2 -PassThru -ErrorAction Stop
    }
    catch {
        throw "Data files need the module Import-ConfigData, version 0.2.1.2 or later. To install it, run: Install-PSResource Import-ConfigData ($($_.Exception.Message))"
    }

    $data = & $module.ExportedCommands['Import-ConfigData'] -Path ([WildcardPattern]::Escape($File)) -ErrorAction Stop
    ConvertTo-PoshspecData $data
}

# Makes the data the same for all formats: tables ignore case, lists are arrays, and dates are DateTime.
function ConvertTo-PoshspecData($Value) {
    if ($Value -is [System.Collections.IDictionary]) {
        $table = [ordered]@{}
        # Not .Keys, which would return an entry with that name.
        foreach ($key in $Value.get_Keys()) {
            if ($table.Contains([string]$key)) { throw "The field '$key' is there twice. Upper and lower case are the same." }
            $table[[string]$key] = ConvertTo-PoshspecData $Value[$key]
        }
        return $table
    }
    if ($Value -is [System.Collections.IList]) {
        $list = [object[]]::new($Value.Count)
        for ($i = 0; $i -lt $list.Count; $i++) { $list[$i] = ConvertTo-PoshspecData $Value[$i] }
        return , $list
    }
    if ($null -ne $Value -and $Value.GetType().FullName -eq 'Tomlyn.TomlDateTime') { return $Value.DateTime.DateTime }
    $Value
}
