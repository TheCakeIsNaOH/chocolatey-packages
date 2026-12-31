Import-Module chocolatey-au

function global:au_BeforeUpdate {
    Get-RemoteFiles -Purge -NoSuffix
}

function global:au_SearchReplace {
    @{
        ".\tools\chocolateyinstall.ps1" = @{
            "(?i)(^\s*file64\s*=\s*)(.*)" = "`$1Join-Path `$toolsDir '$($Latest.FileName64)'"
        }
        ".\legal\VERIFICATION.txt" = @{
            "(?i)(\s+x64:).*"     = "`${1} $($Latest.URL64)"
            "(?i)(checksum64:).*" = "`${1} $($Latest.Checksum64)"
        }
        "ladybird.nuspec" = @{
            "(?i)(<releaseNotes>).*(</releaseNotes>)" = "`$1$($Latest.ReleaseNotes)`$2"
        }
    }
}

function global:au_GetLatest {
    $manifest = Invoke-RestMethod -Uri 'https://download.ladybird.org/releases.json' -UseBasicParsing
    $release  = $manifest.releases | Select-Object -First 1
    $windows  = $release.downloads | Where-Object { $_.platform -eq 'Windows' -and $_.architecture -eq 'x64' }

    @{
        Version      = "$($release.version)-alpha"
        URL64        = $windows.url
        ReleaseNotes = $release.release_notes
    }
}

Update-Package -ChecksumFor none
