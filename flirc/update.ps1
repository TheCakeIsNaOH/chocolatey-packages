Import-Module Chocolatey-AU

function global:au_SearchReplace {
   @{
        ".\tools\chocolateyinstall.ps1" = @{
      "(?i)(^\s*url\s*=\s*)('.*')" = "`$1'$($Latest.URL32)'"
      "(?i)(^\s*checksum\s*=\s*)('.*')" = "`$1'$($Latest.Checksum32)'"
        }
    }
}

function global:au_BeforeUpdate {
    $Latest.Checksum32 = Get-RemoteChecksum $Latest.URL32
}

function global:au_GetLatest {
    $updatesApiUrl = "https://update.flirc.tv/skipapp/release/win/appcast.xml?token=skipAppUpdate"
    [xml]$updatesApiPage = Invoke-WebRequest -Uri $updatesApiUrl -UseBasicParsing
    
    $enclosure =  $updatesApiPage.rss.channel.item.enclosure | Where-Object os -eq "windows-x64"

    $url32 = $enclosure.url
    $version = $enclosure.version

    return @{ Version = $version; URL32 = $url32 }
}

Update-Package -ChecksumFor none
