@{
    RootModule           = 'poshspec.psm1'
    ModuleVersion        = '3.3.0'
    GUID                 = '9acd212e-b24a-4eea-b29c-684d3b797225'
    Author               = 'Chris Hunt'
    CompanyName          = 'Ticketmaster'
    Copyright            = '(c) 2016 Ticketmaster. All rights reserved.'
    Description          = 'Infrastructure Testing DSL running in Pester'

    # Pester 6 needs PowerShell 7.4 or later.
    PowerShellVersion    = '7.4'
    CompatiblePSEditions = @('Core')
    RequiredModules      = @(@{ ModuleName = 'Pester'; ModuleVersion = '6.3.0' })

    # Keep these lists explicit, so that PowerShell can find the commands without loading the module.
    FunctionsToExport    = @(
        # Keywords
        'AppPool'
        'AuditPolicy'
        'CimObject'
        'DnsHost'
        'File'
        'Firewall'
        'Folder'
        'Hotfix'
        'Http'
        'Interface'
        'LocalGroup'
        'LocalUser'
        'Package'
        'Ping'
        'Registry'
        'RunningProcess'
        'SecurityOption'
        'ServerFeature'
        'Service'
        'Share'
        'SoftwareProduct'
        'TcpPort'
        'UserRightsAssignment'
        'Volume'
        'WebSite'

        # Assertions
        'Assert-BeAbsent'
        'Assert-BePresent'
        'Assert-HaveProperty'
        'Assert-HaveValue'
        'Assert-NotHaveProperty'

        # Tests in YAML, TOML, JSON and PSD1 files
        'Import-PoshspecTest'
        'Invoke-Poshspec'

        # For plugin modules. Do not break these: plugins have their own releases.
        'Get-PoshspecOperatorParameter'
        'Invoke-PoshspecTest'
    )
    AliasesToExport      = @(
        'Should-BeAbsent'
        'Should-BePresent'
        'Should-HaveProperty'
        'Should-HaveValue'
        'Should-NotHaveProperty'
    )
    CmdletsToExport      = @()
    VariablesToExport    = @()

    PrivateData          = @{
        PSData = @{
            Tags       = @('Pester', 'Infrastructure', 'Testing', 'Windows', 'Linux', 'YAML', 'TOML', 'JSON', 'PSEdition_Core')
            ProjectUri = 'https://github.com/cdhunt/poshspec'
            IconUri    = 'https://raw.githubusercontent.com/cdhunt/poshspec/main/assets/icon-128.png'
        }
    }
}
