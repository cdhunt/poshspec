<#
.SYNOPSIS
    Test a Windows Server feature.
.DESCRIPTION
    Test that a feature is installed, or test one of its properties. An operator without a property tests Installed.
    Get-WindowsFeature is only available on Windows Server, so this keyword fails on Windows client.

    Without an operator the test passes if the feature is installed. The operators are -Be, -NotBe, -Match, -NotMatch,
    -BeGreaterThan, -BeLessThan and -NotExist. Add -Because to give a reason.
.PARAMETER Target
    The name of the Windows feature.
.PARAMETER Property
    The property to test. Defaults to Installed.
.EXAMPLE
    ServerFeature Web-Server
.EXAMPLE
    ServerFeature Telnet-Client -NotExist
.EXAMPLE
    ServerFeature Web-Server -Be $true
.EXAMPLE
    ServerFeature Remote-Access InstallState -Be Available
#>
function ServerFeature {
    [CmdletBinding(DefaultParameterSetName = 'Exist')]
    param(
        [Parameter(Mandatory, Position = 1)]
        [string]$Target,

        [Parameter(Position = 2)]
        [ValidateSet('BestPracticesModelId', 'DependsOn', 'Depth', 'DisplayName', 'FeatureType', 'Installed', 'InstallState',
            'Name', 'Notification', 'Parent', 'Path', 'ServerComponentDescriptor', 'SubFeatures', 'SystemService')]
        [string]$Property
    )
    dynamicparam { Get-PoshspecOperatorParameter -NotExist }
    end {
        Invoke-PoshspecTest -Keyword ServerFeature -BoundParameters $PSBoundParameters -DefaultProperty Installed -Getter {
            param($Bound)
            $ProgressPreference = 'SilentlyContinue'
            Import-PoshspecCommand -Name Get-WindowsFeature -Module ServerManager -Hint 'It is only available on Windows Server.'
            $feature = Get-WindowsFeature -Name $Bound.Target -ErrorAction Stop
            # Features that are known but not installed are returned too. They only count when their properties are tested.
            if ($Bound.Property -or (Get-PoshspecOperator -BoundParameters $Bound)) { $feature }
            else { $feature | Where-Object Installed }
        }
    }
}
