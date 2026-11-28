$root = Split-Path $PSScriptRoot -Parent

$channels = @{}
$files = Get-ChildItem "$root/data" -Filter "*.m3u"

# Build channel lookup table
foreach ($file in $files) {
    $lines = Get-Content $file.FullName

    for ($i = 0; $i -lt $lines.Count - 1; $i++) {
        $line = $lines[$i]

        if ($line -match '^#EXTINF:.*tvg-id="([^"]+)"') {
            $id = $Matches[1]
            $url = $lines[$i + 1].Trim()

            if ($url -notmatch '^https?://') {
                continue
            }

            if (-not $channels.ContainsKey($id)) {
                $channels[$id] = @()
            }

            $channels[$id] += @{
                Metadata = $line
                Url      = $url
            }
        }
    }
}

# Generate playlist
$result = [System.Collections.Generic.List[string]]::new()
$result.Add('#EXTM3U')

$category = "Favorites"
$found = 0
$missing = 0

foreach ($line in Get-Content "$root/favorites.txt") {
    $line = $line.Trim()

    if (-not $line) {
        continue
    }

    if ($line.StartsWith("#")) {
        $category = $line.Substring(1).Trim()
        continue
    }

    $id = $line

    if (-not $channels.ContainsKey($id)) {
        Write-Warning "Channel not found: $id"
        $missing++
        continue
    }

    foreach ($channel in ($channels[$id] |
        Sort-Object -Property { $_.Url } -Unique)) {

        $metadata = $channel.Metadata.Replace(
            [regex]::Match(
                $channel.Metadata,
                'group-title="[^"]*"'
            ).Value,
            "group-title=`"$category`""
        )

        $result.Add($metadata)
        $result.Add($channel.Url)
    }

    $found++
}

# Save generated playlist
$result | Set-Content "$root/oleg.m3u" -Encoding utf8

Write-Host "Found channels: $found"
Write-Host "Missing channels: $missing"
Write-Host "Playlist generated successfully."