$ErrorActionPreference = "Stop"

$root = Split-Path $PSScriptRoot -Parent
$dataDir = Join-Path $root "data"

New-Item -ItemType Directory -Path $dataDir -Force | Out-Null

$sources = @{
    "sports.m3u" = "https://iptv-org.github.io/iptv/categories/sports.m3u"
    "russian.m3u" = "https://iptv-org.github.io/iptv/languages/rus.m3u"
}

foreach ($source in $sources.GetEnumerator()) {
    Write-Host "Downloading $($source.Key)..."

    $target = Join-Path $dataDir $source.Key
    $temp = "$target.tmp"

    Invoke-WebRequest -Uri $source.Value -OutFile $temp

    if ((Get-Content $temp -TotalCount 1) -notmatch '^#EXTM3U') {
        throw "Invalid M3U file: $($source.Key)"
    }

    Move-Item $temp $target -Force

    Write-Host "Downloaded $($source.Key)"
}

Write-Host "All source playlists updated successfully."