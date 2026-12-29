# Keeps the documentation in step with the module.

BeforeDiscovery {
    . $PSScriptRoot/Setup.ps1
    $root = Split-Path $PSScriptRoot
    $keywords = (Get-Command -Module poshspec -CommandType Function | Where-Object Name -NotLike '*-*').Name
    $pages = @(Get-Item "$root/README.md") + @(Get-ChildItem "$root/docs" -Filter *.md -Recurse) + @(Get-Item "$root/Plugins/*/README.md") |
        ForEach-Object { @{ Page = [IO.Path]::GetRelativePath($root, $_.FullName).Replace('\', '/'); Path = $_.FullName } }
}

BeforeAll {
    . $PSScriptRoot/Setup.ps1
    $docs = Join-Path (Split-Path $PSScriptRoot) 'docs'
    $keywords = (Get-Command -Module poshspec -CommandType Function | Where-Object Name -NotLike '*-*').Name

    function Get-Example([string]$Path) {
        [regex]::Matches((Get-Content -LiteralPath $Path -Raw).Replace("`r", ''), '(?ms)^```powershell\n(.*?)^```') |
            ForEach-Object { $_.Groups[1].Value }
    }
}

Describe 'Documentation' {
    It '<_> has a page, and is in the list' -ForEach $keywords {
        "$docs/keywords/$_.md" | Test-Path | Should-BeTrue
        Get-Content "$docs/README.md" -Raw | Should-MatchString "\(keywords/$_\.md\)"
    }

    It 'has no page for a keyword that does not exist' {
        (Get-ChildItem "$docs/keywords").BaseName | Where-Object { $_ -notin $keywords } | Should-BeNull
    }

    It '<Page> has links that work' -ForEach $pages {
        $broken = foreach ($match in [regex]::Matches((Get-Content -LiteralPath $Path -Raw), '\]\((?!https?://)([^)#]*)(?:#([^)]+))?\)')) {
            $target = $match.Groups[1].Value ? (Join-Path (Split-Path $Path) $match.Groups[1].Value) : $Path
            if (-not (Test-Path -LiteralPath $target)) { $match.Value; continue }
            if ($match.Groups[2].Value) {
                $anchors = Select-String -LiteralPath $target -Pattern '^#+ (.+)$' |
                    ForEach-Object { $_.Matches[0].Groups[1].Value.ToLower() -replace '[^\w\- ]' -replace ' ', '-' }
                if ($match.Groups[2].Value -notin $anchors) { $match.Value }
            }
        }
        $broken | Should-BeNull
    }

    It '<Page> has examples without syntax errors' -ForEach $pages {
        $broken = foreach ($example in Get-Example $Path) {
            $errors = $null
            $null = [System.Management.Automation.Language.Parser]::ParseInput($example, [ref]$null, [ref]$errors)
            $errors | ForEach-Object Message
        }
        $broken | Should-BeNull
    }

    # Lets Pester discover the examples, without running the tests. That is enough for PowerShell to check the
    # parameters of every keyword. Some examples use Windows variables such as $env:ProgramData.
    # Plugins.Tests.ps1 does this for the plugins.
    It '<Page> has examples that use the keywords correctly' -ForEach ($pages | Where-Object Page -NotLike 'Plugins/*') -Skip:(-not $IsWindows) {
        $examples = foreach ($example in Get-Example $Path) {
            $code = $example -replace '(?m)^Import-Module poshspec$'
            $commands = [System.Management.Automation.Language.Parser]::ParseInput($code, [ref]$null, [ref]$null).EndBlock.Statements |
                ForEach-Object { $_.PipelineElements ? $_.PipelineElements[0].GetCommandName() : 'other' }
            # Only run tests. Other examples, such as installing the module, must not be executed.
            if ($commands -and -not ($commands | Where-Object { $_ -notin @($keywords; 'Describe'; 'It') })) { $code }
        }
        if (-not $examples) { return }

        $spec = Join-Path $TestDrive 'Examples.Tests.ps1'
        Set-Content $spec "Describe d {`n$($examples -join "`n")`n}"
        $configuration = New-PesterConfiguration
        $configuration.Run.Path = $spec
        $configuration.Run.SkipRun = $true
        $configuration.Run.PassThru = $true
        $configuration.Output.Verbosity = 'None'
        $result = Invoke-Pester -Configuration $configuration
        "$($result.Containers.ErrorRecord)" | Should-Be ''
        $result.TotalCount | Should-BeGreaterThan 0
    }

    It 'docs/data-files.md has the same tests in every format' {
        $text = (Get-Content "$docs/data-files.md" -Raw).Replace("`r", '')
        $names = foreach ($format in 'powershell', 'yaml', 'toml', 'json', 'psd1') {
            $example = [regex]::Matches($text, "(?ms)^``````$format\n(.*?)^``````").ForEach({ $_.Groups[1].Value }) | Where-Object { $_ -match 'Web server' }
            @($example).Count | Should-Be 1
            $configuration = @{ Run = @{ SkipRun = $true; PassThru = $true }; Output = @{ Verbosity = 'None' } }
            if ($format -eq 'powershell') {
                $configuration.Run.Path = Join-Path $TestDrive 'Web.Tests.ps1'
                Set-Content $configuration.Run.Path $example
                $result = Invoke-Pester -Configuration $configuration
            }
            else {
                Set-Content "$TestDrive/web.$format" $example
                $result = Invoke-Poshspec "$TestDrive/web.$format" -Configuration $configuration
            }
            $result.TotalCount | Should-Be 3
            # 10GB is a number in PowerShell and PSD1, and text in the other formats.
            $result.Tests.ExpandedPath -replace '10GB', 10GB -join "`n"
        }
        $names | Select-Object -Unique | Should-BeString $names[0]
    }
}
