if (!$env:SCOOP_HOME) { $env:SCOOP_HOME = Resolve-Path (scoop prefix scoop) }
. "$env:SCOOP_HOME\test\Import-Bucket-Tests.ps1"

Describe 'GitHub version checks' {
    It 'uses a GitHub repository homepage for every shorthand checkver' {
        Get-ChildItem "$PSScriptRoot/bucket" -Filter '*.json' | ForEach-Object {
            $manifest = Get-Content $_.FullName -Raw | ConvertFrom-Json
            if ($manifest.checkver -is [string] -and $manifest.checkver -eq 'github') {
                $manifest.homepage | Should -Match '^https://((www\.)?github\.com/[\w.-]+/[\w.-]+/?)$' -Because $_.Name
            }
        }
    }

    It 'preserves the full Hok prerelease version' {
        $manifest = Get-Content "$PSScriptRoot/bucket/hok.json" -Raw | ConvertFrom-Json
        $match = [regex]::Match('v0.1.0-beta.7', $manifest.checkver.regex)
        $match.Groups[1].Value | Should -Be '0.1.0-beta.7'
    }
}
