# The .NET libraries that Build.ps1 downloads from nuget.org to lib. The hash is the SHA512 of the package.
# To update: change the versions, and take the dependencies from the package page of KubernetesClient.
@{
    Framework = 'net8.0'
    Packages  = @(
        @{
            Name    = 'KubernetesClient'
            Version = '21.0.41'
            Hash    = '7c76be26ad02d4d0940af53217e3beeb3981a41fb108117e5df4f3fe10e3a0005de5c9e02d99b393582c7dadefd3547edb4f95c769d15a7b41175ec84788136f'
        }
        @{
            Name    = 'Fractions'
            Version = '8.3.2'
            Hash    = '7dac39fb955e1587a7aa5c09f00bf623e14ecbf20b44f5766af6c47b58f2ea35f2e666e158c5c3fd53fa3d60bd83a2305235c21eabe69d5beb3b814b6941ad63'
        }
        @{
            Name    = 'YamlDotNet'
            Version = '18.1.0'
            Hash    = 'b9ec6e231b7b90819a5a5a7e2a3e554ed10012205f9712e890b69fa57f570d029bda369375d8a894b9476c571766b985c5eeaf6b474bae9bb9d47b594274abce'
        }
    )
}
