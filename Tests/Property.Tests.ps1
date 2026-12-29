BeforeAll {
    . $PSScriptRoot\Setup.ps1
    $sample = [PSCustomObject]@{
        State        = 'Started'
        Empty        = $null
        'a.b'        = 'literal'
        Model        = [PSCustomObject]@{ Identity = 'Pool' }
        Applications = @{ '/' = [PSCustomObject]@{ Path = '/root' } }
        Bindings     = @([PSCustomObject]@{ Protocol = 'http' }, [PSCustomObject]@{ Protocol = 'https' })
        Labels       = [System.Collections.Generic.Dictionary[string, string]]::new()
        Settings     = @{ Keys = 'a value'; Other = 'b' }
    }
    $sample.Labels.Add('app', 'web')
    $sample.Labels.Add('App', 'other')
}

Describe 'Resolve-PoshspecProperty' {
    It 'reads <Path>' -ForEach @(
        @{ Path = 'State'; Expected = 'Started' }
        @{ Path = 'state'; Expected = 'Started' }
        @{ Path = 'a.b'; Expected = 'literal' }
        @{ Path = 'Model.Identity'; Expected = 'Pool' }
        @{ Path = 'Applications["/"].Path'; Expected = '/root' }
        @{ Path = "Applications['/'].Path"; Expected = '/root' }
        @{ Path = 'Labels.app'; Expected = 'web' }
        @{ Path = 'Labels.App'; Expected = 'other' }
        @{ Path = 'Labels["app"]'; Expected = 'web' }
        @{ Path = 'Settings.keys'; Expected = 'a value' }
        @{ Path = 'Settings.other'; Expected = 'b' }
        @{ Path = 'Bindings.Count'; Expected = 2 }
        @{ Path = 'Bindings[1].Protocol'; Expected = 'https' }
        @{ Path = 'Bindings.Protocol'; Expected = 'http https' }
    ) {
        $result = InModuleScope poshspec -Parameters @{ o = $sample; p = $Path } { Resolve-PoshspecProperty $o $p }
        $result.Found | Should-BeTrue
        "$($result.Value)" | Should-Be "$Expected"
    }

    It 'finds a property that is null' {
        $result = InModuleScope poshspec -Parameters @{ o = $sample } { Resolve-PoshspecProperty $o Empty }
        $result.Found | Should-BeTrue
        $result.Value | Should-BeNull
    }

    It 'does not find <_>' -ForEach 'Nope', 'Model.Nope', 'Empty.Length2', 'Applications["x"].Path', 'Bindings[9].Protocol',
    'ToString()', 'Model..Identity', '.State', 'State.', '$(throw 1)' {
        (InModuleScope poshspec -Parameters @{ o = $sample; p = $_ } { Resolve-PoshspecProperty $o $p }).Found | Should-BeFalse
    }
}
