# Installs a module from the PowerShell Gallery, unless a suitable version is already there, for example from the cache.
# With a cache, the workflows also work when the gallery is slow or down.
param(
    [Parameter(Mandatory)]
    [string]$Name,

    [version]$Minimum = '0.0',

    # The first version that is too new
    [version]$Below = '9999.0',

    [switch]$SkipDependencyCheck
)

$ErrorActionPreference = 'Stop'
# The cache has the modules of the user. The runners also have modules of their own, but those can be older.
$found = Get-InstalledPSResource -Name $Name -Scope CurrentUser -ErrorAction Ignore | Where-Object { $_.Version -ge $Minimum -and $_.Version -lt $Below }
if ($found) {
    Write-Host "$Name $($found[0].Version) is already installed"
    return
}
Write-Host "Installing $Name"
# With a range, Install-PSResource can choose an old version of a module that has many, so use one only if it was asked for
$range = if ($PSBoundParameters.ContainsKey('Minimum') -or $PSBoundParameters.ContainsKey('Below')) { @{ Version = "[$Minimum,$Below)" } } else { @{} }
Install-PSResource -Name $Name @range -Repository PSGallery -TrustRepository -SkipDependencyCheck:$SkipDependencyCheck
