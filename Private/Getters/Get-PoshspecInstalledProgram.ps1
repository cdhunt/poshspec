# Lists the programs registered in the uninstall registry keys.
function Get-PoshspecInstalledProgram([switch]$IncludeUser) {
    $keys = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
        if ($IncludeUser) { 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*' }
    )
    # Some installers write malformed values that cannot be read. Skip those entries.
    Get-ItemProperty -Path $keys -ErrorAction SilentlyContinue | Where-Object DisplayName
}
