# ChangeLog

## [3.3.1] - 2026-12-29

### Added

* A logo, which the PowerShell Gallery shows as the icon of the module.

## [3.3.0] - 2026-12-29

### Added

* Tests can be written in YAML, TOML, JSON and PSD1 files. `Invoke-Poshspec` runs such a file, and `Import-PoshspecTest` uses it in a spec. This needs the module `Import-ConfigData`, which is not installed with poshspec. See [Tests in data files](https://github.com/cdhunt/poshspec/blob/main/docs/data-files.md).

## [3.2.0] - 2026-12-29

### Added

* Plugins: other modules can add their own keywords and assertions, with their own releases. `Invoke-PoshspecTest` and `Get-PoshspecOperatorParameter` are now public for this. See [Create a plugin](https://github.com/cdhunt/poshspec/blob/main/docs/create-a-plugin.md).
* Three plugins, published as separate modules: `poshspec.Sql`, `poshspec.Azure` and `poshspec.Kubernetes`.

### Fixed

* A property path that reads a typed .NET dictionary, such as `Labels.app`, failed with an error.

## [3.1.0] - 2026-12-29

### Added

* `Ping` tests that a computer answers a ping, on Windows and Linux. Based on the idea in [ticketmaster/poshspec#56](https://github.com/ticketmaster/poshspec/pull/56).

## [3.0.0] - 2026-12-29

Rebuilt for PowerShell 7 and Pester 6. Existing specs must be changed; the README has a table of old and new syntax.

### Changed

* **Breaking:** Requires PowerShell 7.4 and Pester 6.3.0 or later.
* **Breaking:** Keywords take an operator parameter (`-Be`, `-NotBe`, `-Match`, `-NotMatch`, `-BeGreaterThan`, `-BeLessThan`, `-NotExist`) instead of a `{ Should ... }` block. There is no case-sensitive comparison.
* **Breaking:** Property paths no longer run code, so method calls such as `ToString()` and `Where({...})` do not work. Use an assertion in an `It` block instead.
* **Breaking:** `Package` reads the installed programs from the registry, because PowerShell 7 has no package provider for them. It does not find NuGet or PowerShell packages.
* **Breaking:** `WebSite` and `AppPool` always use the `IISAdministration` module.
* A missing resource or property fails every comparison. Version 2 passed `Should -Not -Be` for a missing resource.
* An error such as "access denied" fails the test with that error, instead of looking like a missing resource.
* `Http` can test error statuses such as 404. `BaseResponse` and `Headers` have the types that PowerShell 7 uses.
* `LocalGroup` finds only local groups, not domain groups.
* `SecurityOption` returns text values without the quotes around them.
* `UserRightsAssignment` fails only its own test when not run as Administrator, instead of the whole file.
* The project moved to [cdhunt/poshspec](https://github.com/cdhunt/poshspec). Pushing a version tag there publishes the module.
* `Build.ps1` no longer uses psake or changes the version number. It publishes with PSResourceGet.

### Added

* Linux support for `File`, `Folder`, `Http`, `TcpPort` and `Volume`. Other keywords fail there with a clear message.
* `RunningProcess` tests a process, on Windows and Linux.
* Assertions for use in any `It` block: `Should-BePresent`, `Should-BeAbsent`, `Should-HaveProperty`, `Should-NotHaveProperty` and `Should-HaveValue`.
* `-Because` on every keyword, and `-ContentMatch` and `-NotContentMatch` on `File`.
* An optional property on `File`, `Folder`, `Hotfix`, `DnsHost`, `LocalGroup` and `Share`.
* Documentation in the `docs` folder, based on the wiki.
* Tests run on GitHub Actions, on Windows and Linux, including tests of every keyword against a real system.

### Fixed

* `TcpPort` with `PingSucceeded` or `PingReplyDetails` always failed when the port was open.
* `UserRightsAssignment ByAccount` failed for accounts with a right that is new in recent Windows versions.
* Names that contain quotes, `$` or other special characters.

## [2.2.8] - 2019-10-21

### Fixed

* [BugFix] Fixed issue with `SoftwareProduct` where it was prompting for the `Path` parameter due to an unescaped variable - Thanks [@Glober777](https://github.com/Glober777)

## [2.2.7] - 2019-06-13

### Added

* Added `SecurityOption` function for validating Local Security Policy Security Option settings -- Thanks [@markwragg](https://github.com/markwragg)

## [2.2.2] - 2018-06-22

### Fixed

* [BugFix] Loading of Pester module moved to the `RequiredModules` field of the Manifest as loading it via `Import-Module` was causing PowerShell Gallery to think the Pester cmdlets were part of this module, which caused issues installing PoshSpec unless `-NoClobber` was used. - Thanks [@AspenForester](https://github.com/AspenForester)

## [2.2.1] - 2017-05-13

### Changed

* Added PropertyExpression to `Get-PoshspecParams`
* Support added to Website and AppPool for accessing property values through dot notation.
See [#52](https://github.com/Ticketmaster/poshspec/pull/52) for details. Thanks [Jesse Gigler](https://github.com/jgigler).

## [2.1.19] - 2017-04-25

### Changed

* Expanded functionality for WebSite and AppPool [#49](https://github.com/Ticketmaster/poshspec/pull/49) [#50](https://github.com/Ticketmaster/poshspec/pull/50)

## [2.1.16] - 2017-02-15

### Changed

* Improved handling of single quotes in Package function

## [2.1.12] - 2016-07-26

### Added

* Added Functions for
  * LocalUser
  * AuditPolicy
  * Volume
  * ServerFeature
  * Share
  * UserRightsAssignment

### Changed

* Improved handling of single quotes  in Package function

## [2.1.10] - 2016-07-05

### Changed

* Added `-UseBasicParsing` switch to Http test function so that it works on a headless deployment (no Internet Explorer) - Thanks [@Sam-Martin](https://github.com/Sam-Martin)

## [2.1.6] - 2016-05-27

### Added

* Added Functions for
  * Firewall

## [2.1.0]

### Added

* Added Functions for
  * CheckSite
  * CheckAppPool
  * WebSite
  * SoftwareProduct

### Changed

* Broke Down PSM1 to Many Different Functions in their own files [No change in functionality]

## [1.2.2]

### Added

* Merged PR including 5 new functions
  * Package
  * LocalGroup
  * Interface
  * Folder
  * DnsHost

## [1.1.0]

* Public release.

## [1.0]

* Complete refactor to improve unit testing.
* Build unit tests.

## [0.3]

* Better Help
* A bug fix

## [0.2]

Reworked all functions.

* Now using Cmdlet syntax to provider better Parameter handling.
* Assertions are now defined in the test script for better flexibility.

## [0.1]

* Initial 6 functions
