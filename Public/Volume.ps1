<#
.SYNOPSIS
    Test a volume.
.DESCRIPTION
    Test that a volume exists, or test one of its properties.

    Linux does not have Get-Volume. There, Get-PSDrive is used. It only knows the root file system and the temporary
    folder, and only the properties Size, SizeRemaining and Path are available.

    Without an operator the test passes if the volume exists. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The drive letter or file system label of the volume. On Linux, its path: /.
.PARAMETER Property
    The property of the volume to test.
.EXAMPLE
    Volume C HealthStatus -Be Healthy
.EXAMPLE
    Volume C FileSystem -Be NTFS
.EXAMPLE
    Volume D AllocationUnitSize -Be 64KB
.EXAMPLE
    Volume MyFileSystemLabel SizeRemaining -BeGreaterThan 1GB
.EXAMPLE
    Volume / SizeRemaining -BeGreaterThan 1GB
#>
function Volume {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [Alias('Name')]
        [string]$Target,

        [Parameter(Position = 2)]
        [ValidateSet('AllocationUnitSize', 'DedupMode', 'DriveLetter', 'DriveType', 'FileSystem', 'FileSystemLabel',
            'FileSystemType', 'HealthStatus', 'ObjectId', 'OperationalStatus', 'Path', 'Size', 'SizeRemaining')]
        [string]$Property
    )
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }
    end {
        Invoke-PoshspecTest -Keyword Volume -CrossPlatform -BoundParameters $PSBoundParameters -Getter {
            param($Bound)
            if (-not $IsWindows) { return Get-PoshspecDrive -Path $Bound.Target }

            if ($Bound.Target.Length -eq 1) {
                $volume = Get-Volume -DriveLetter $Bound.Target -ErrorAction SilentlyContinue
                if ($volume) { return $volume }
            }
            Get-Volume -FileSystemLabel $Bound.Target -ErrorAction Stop
        }
    }
}
