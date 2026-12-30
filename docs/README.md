# PoshSpec documentation

PoshSpec tests infrastructure with [Pester](https://pester.dev). One line describes one test:

```powershell
Service w32time -Be Running
```

## Why

Doesn't PowerShell DSC, or your deployment tool, already make sure of this? Yes, but those tools check what they configured themselves. A separate test confirms that the server does what you need, also when someone changed it by hand or when the configuration itself is wrong.

## Guides

- [Getting started](getting-started.md): install poshspec and run your first tests
- [Writing tests](writing-tests.md): operators, properties, and what makes a test pass or fail
- [Assertions](assertions.md): test anything that has no keyword
- [Data files](data-files.md): write the tests in YAML, TOML, JSON or PSD1
- [Linux](linux.md): what works there
- [Upgrading from version 2](../README.md#upgrading-from-version-2)

## Keywords

| Keyword | Tests | Runs on |
|---|---|---|
| [AppPool](keywords/AppPool.md) | IIS application pool | Windows with IIS |
| [AuditPolicy](keywords/AuditPolicy.md) | Audit policy | Windows, as Administrator |
| [CimObject](keywords/CimObject.md) | Property of a CIM class | Windows |
| [DnsHost](keywords/DnsHost.md) | DNS name | Windows |
| [File](keywords/File.md) | File and its contents | Windows, Linux |
| [Firewall](keywords/Firewall.md) | Windows Firewall rule | Windows |
| [Folder](keywords/Folder.md) | Folder | Windows, Linux |
| [Hotfix](keywords/Hotfix.md) | Windows hotfix | Windows |
| [Http](keywords/Http.md) | Response of a web service | Windows, Linux |
| [Interface](keywords/Interface.md) | Network adapter | Windows |
| [LocalGroup](keywords/LocalGroup.md) | Local group | Windows |
| [LocalUser](keywords/LocalUser.md) | Local user | Windows |
| [Package](keywords/Package.md) | Installed program, by name | Windows |
| [Ping](keywords/Ping.md) | Answer to a ping | Windows, Linux |
| [Registry](keywords/Registry.md) | Registry key or value | Windows |
| [RunningProcess](keywords/RunningProcess.md) | Running process | Windows, Linux |
| [SecurityOption](keywords/SecurityOption.md) | Security option in the local policy | Windows, as Administrator |
| [ServerFeature](keywords/ServerFeature.md) | Windows Server feature | Windows Server |
| [Service](keywords/Service.md) | Service | Windows |
| [Share](keywords/Share.md) | File share | Windows |
| [SoftwareProduct](keywords/SoftwareProduct.md) | Installed software, by regular expression | Windows |
| [TcpPort](keywords/TcpPort.md) | TCP port | Windows, Linux |
| [UserRightsAssignment](keywords/UserRightsAssignment.md) | User rights of accounts | Windows, as Administrator |
| [Volume](keywords/Volume.md) | Volume | Windows, Linux |
| [WebSite](keywords/WebSite.md) | IIS web site | Windows with IIS |

## Plugins

Plugins are separate modules with more keywords. Install and import the plugin, and poshspec is loaded with it.

| Plugin | Tests |
|---|---|
| [poshspec.Sql](../Plugins/poshspec.Sql/README.md) | Connections to SQL Server |
| [poshspec.Azure](../Plugins/poshspec.Azure/README.md) | Azure resources, with the Az modules |
| [poshspec.Kubernetes](../Plugins/poshspec.Kubernetes/README.md) | Kubernetes resources |

To find plugins of others, run `Find-PSResource -Tag poshspec-plugin`. To make your own, see [Create a plugin](create-a-plugin.md).

## Contributing

- [Create a plugin](create-a-plugin.md)
- [Create a keyword](create-a-keyword.md)
- [How poshspec works](how-poshspec-works.md): from a keyword to a Pester test
- [Contributors](contributors.md)
