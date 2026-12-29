# Makes sure a command from an optional Windows module is available, or fails with an explanation.
function Import-PoshspecCommand([string]$Name, [string]$Module, [string]$Hint) {
    if (Get-Command -Name $Name -ErrorAction Ignore) { return }
    try {
        # A module written for Windows PowerShell loads through the compatibility layer, which writes a warning.
        Import-Module -Name $Module -Scope Global -WarningAction SilentlyContinue -ErrorAction Stop
    }
    catch {
        throw "$Name is not available on this computer. $Hint ($($_.Exception.Message))"
    }
}
