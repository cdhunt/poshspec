# A file that fails to load fails the import. The manifest limits what is exported.
foreach ($folder in 'Private', 'Public') {
    foreach ($file in Get-ChildItem -Path (Join-Path $PSScriptRoot $folder) -Filter *.ps1 -Recurse) {
        . $file.FullName
    }
}

Export-ModuleMember -Function *
