# Gets a file, folder or registry key. The path is taken literally first, so names with [ ] work; wildcards still do too.
function Get-PoshspecItem([string]$Path) {
    if (Test-Path -LiteralPath $Path) {
        Get-Item -LiteralPath $Path -Force -ErrorAction Stop
    }
    elseif ([WildcardPattern]::ContainsWildcardCharacters($Path)) {
        Get-Item -Path $Path -Force -ErrorAction Stop
    }
    else {
        Get-Item -LiteralPath $Path -Force -ErrorAction Stop
    }
}
