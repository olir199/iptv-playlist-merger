function Get-PlaylistSources {
    param([string]$ConfigPath)

    $sources = Get-Content $ConfigPath -Raw -ErrorAction Stop |
        ConvertFrom-Json -AsHashtable -ErrorAction Stop

    if (-not $sources -or $sources.Count -eq 0) {
        throw "No playlist sources configured."
    }

    return $sources
}

function Get-PlaylistStreams {
    param([string]$Path)

    $lines = Get-Content $Path -ErrorAction Stop

    $metadata = $null

    foreach ($line in $lines) {
        $line = $line.Trim()

        if ($line -match '^#EXTINF:') {
            $metadata = $line
            continue
        }

        if ($metadata -and $line -match '^https?://') {
            [PSCustomObject]@{
                Metadata = $metadata
                Url      = $line
            }

            $metadata = $null
        }
    }
}

function Test-Playlist {
    param([string]$Path)

    if (-not (Test-Path $Path -PathType Leaf)) {
        return $false
    }

    $header = Get-Content $Path -TotalCount 1

    if ($header -notmatch '^#EXTM3U') {
        return $false
    }

    $streams = @(Get-PlaylistStreams -Path $Path)

    return ($streams.Count -gt 0)
}

Export-ModuleMember -Function @(
    "Get-PlaylistSources"
    "Get-PlaylistStreams"
    "Test-Playlist"
)