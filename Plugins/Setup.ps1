# Dot-sourced by the tests of every plugin. Loads poshspec and the plugin, both built or both from source.
param([Parameter(Mandatory)][string]$Plugin)
. $PSScriptRoot/../Tests/Setup.ps1
$PluginManifestPath = if ($env:POSHSPEC_MANIFEST) { Join-Path (Split-Path $env:POSHSPEC_MANIFEST) "../$Plugin/$Plugin.psd1" } else { "$PSScriptRoot/$Plugin/$Plugin.psd1" }
Import-Module $PluginManifestPath -Force
