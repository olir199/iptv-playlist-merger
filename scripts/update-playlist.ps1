$ErrorActionPreference = "Stop"

Import-Module "$PSScriptRoot/PlaylistUtils.psm1" -Force

$root = Split-Path $PSScriptRoot -Parent

$outputFile = Join-Path $root "playlist.m3u"
$tempFile = "$outputFile.tmp"

$configPath = Join-Path $root "config/sources.json"
$sources = Get-PlaylistSources -ConfigPath $configPath

$result = [System.Collections.Generic.List[string]]::new()
$result.Add('#EXTM3U')

$seenUrls = [System.Collections.Generic.HashSet[string]]::new()

$streams = 0
$duplicates = 0

foreach ($source in $sources.Keys) {

    $file = Join-Path "$root/data" $source

    if (-not (Test-Path $file)) {
        Write-Warning "Source unavailable: $source"
        continue
    }

    Write-Host "Processing $source..."

    foreach ($channel in (Get-PlaylistStreams -Path $file)) {

        if (-not $seenUrls.Add($channel.Url)) {
            $duplicates++
            continue
        }

        $result.Add($channel.Metadata)
        $result.Add($channel.Url)

        $streams++
    }
}

if ($streams -eq 0) {
    throw "No streams found. Existing playlist preserved."
}

try {
    $result | Set-Content $tempFile -Encoding utf8

    if (-not (Test-Playlist -Path $tempFile)) {
        throw "Generated playlist is invalid."
    }

    Move-Item $tempFile $outputFile -Force
}
finally {
    if (Test-Path $tempFile) {
        Remove-Item $tempFile -Force
    }
}

Write-Host "Total streams: $streams"
Write-Host "Duplicates removed: $duplicates"
Write-Host "Playlist generated successfully."