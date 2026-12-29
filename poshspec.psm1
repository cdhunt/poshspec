$script:ModuleRoot = $PSScriptRoot

# Private functions first, because the public ones depend on them. A file that fails to load fails the import.
foreach ($folder in 'Private', 'Public') {
    foreach ($file in Get-ChildItem -Path (Join-Path $PSScriptRoot $folder) -Filter *.ps1 -Recurse) {
        . $file.FullName
    }
}

# 'Should' is not an approved verb, so the assertions are Assert-* functions with a Should-* alias.
# This is the convention that Pester recommends for modules.
foreach ($name in 'BePresent', 'BeAbsent', 'HaveProperty', 'NotHaveProperty', 'HaveValue') {
    Set-Alias -Name "Should-$name" -Value "Assert-$name"
}

# The manifest limits what is exported.
Export-ModuleMember -Function * -Alias *
