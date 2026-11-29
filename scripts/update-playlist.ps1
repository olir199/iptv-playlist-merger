$ErrorActionPreference = "Stop"

$root = Split-Path $PSScriptRoot -Parent

$outputFile = Join-Path $root "playlist.m3u"
$tempFile = "$outputFile.tmp"

$configPath = Join-Path $root "config/sources.json"
$sources = Get-Content $configPath -Raw |
    ConvertFrom-Json -AsHashtable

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

    $lines = Get-Content $file

    for ($i = 0; $i -lt $lines.Count - 1; $i++) {

        $line = $lines[$i]

        if ($line -notmatch '^#EXTINF:') {
            continue
        }

        $url = $lines[$i + 1].Trim()

        if ($url -notmatch '^https?://') {
            continue
        }

        # Skip duplicate stream URLs
        if (-not $seenUrls.Add($url)) {
            $duplicates++
            continue
        }

        $result.Add($line)
        $result.Add($url)

        $streams++
    }
}

# Validate generated playlist
if ($streams -eq 0) {
    throw "No streams found. Existing playlist preserved."
}

# Save generated playlist safely
try {
    $result | Set-Content $tempFile -Encoding utf8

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