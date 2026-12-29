@{
    RootModule           = 'poshspec.Kubernetes.psm1'
    ModuleVersion        = '1.0.0'
    GUID                 = 'a3666865-a2a2-45f4-a0d0-65702fcefde6'
    Author               = 'Chris Hunt'
    Copyright            = '(c) Chris Hunt. All rights reserved.'
    Description          = 'poshspec plugin that tests Kubernetes resources'

    PowerShellVersion    = '7.4'
    CompatiblePSEditions = @('Core')
    RequiredModules      = @(@{ ModuleName = 'poshspec'; ModuleVersion = '3.2.0' })

    FunctionsToExport    = @(
        'KubeConfigMap'
        'KubeCronJob'
        'KubeDaemonSet'
        'KubeDeployment'
        'KubeIngress'
        'KubeJob'
        'KubeNamespace'
        'KubeNode'
        'KubePersistentVolume'
        'KubePersistentVolumeClaim'
        'KubePod'
        'KubeSecret'
        'KubeService'
        'KubeServiceAccount'
        'KubeStatefulSet'
    )
    AliasesToExport      = @()
    CmdletsToExport      = @()
    VariablesToExport    = @()

    PrivateData          = @{
        PSData = @{
            Tags       = @('poshspec-plugin', 'poshspec', 'Pester', 'Kubernetes', 'k8s', 'Testing', 'Windows', 'Linux', 'PSEdition_Core')
            ProjectUri = 'https://github.com/cdhunt/poshspec'
        }
    }
}
