# Linux counterpart of Get-Volume. Uses the same property names, so that a spec works on both platforms.
function Get-PoshspecDrive([string]$Path) {
    $drives = Get-PSDrive -PSProvider FileSystem -ErrorAction Stop
    $drive = $drives | Where-Object { $_.Root.TrimEnd('/') -ceq $Path.TrimEnd('/') } | Select-Object -First 1
    if (-not $drive) {
        # Not "absent": the path can be a mounted file system that PowerShell does not list as a drive.
        throw "PowerShell has no drive for '$Path', so it cannot be tested. Available: $($drives.Root -join ', ')"
    }
    [PSCustomObject]@{
        Path          = $drive.Root
        Size          = $drive.Used + $drive.Free
        SizeRemaining = $drive.Free
    }
}
