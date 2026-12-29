@{
    RootModule           = 'poshspec.Sql.psm1'
    ModuleVersion        = '1.0.0'
    GUID                 = '7ca923cb-54ff-420c-b72b-a126e1c3a622'
    Author               = 'Chris Hunt'
    Copyright            = '(c) Chris Hunt. All rights reserved.'
    Description          = 'poshspec plugin that tests connections to SQL Server'

    PowerShellVersion    = '7.4'
    CompatiblePSEditions = @('Core')
    RequiredModules      = @(@{ ModuleName = 'poshspec'; ModuleVersion = '3.2.0' })

    FunctionsToExport    = @('Sql')
    AliasesToExport      = @()
    CmdletsToExport      = @()
    VariablesToExport    = @()

    PrivateData          = @{
        PSData = @{
            Tags       = @('poshspec-plugin', 'poshspec', 'Pester', 'SqlServer', 'Testing', 'Windows', 'Linux', 'PSEdition_Core')
            ProjectUri = 'https://github.com/cdhunt/poshspec'
        }
    }
}
