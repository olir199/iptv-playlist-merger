$ErrorActionPreference = "Stop"

$root = Split-Path $PSScriptRoot -Parent
$dataDir = Join-Path $root "data"

New-Item -ItemType Directory -Path $dataDir -Force | Out-Null

$configPath = Join-Path $root "config/sources.json"

$sources = Get-Content $configPath -Raw |
    ConvertFrom-Json -AsHashtable

if ($sources.Count -eq 0) {
    throw "No playlist sources configured."
}

function Test-Playlist {
    param([string]$Path)

    if (-not (Test-Path $Path)) {
        return $false
    }

    $lines = Get-Content $Path

    return (
        ($lines[0] -match '^#EXTM3U') -and
        ($lines -match '^#EXTINF:').Count -gt 0 -and
        ($lines -match '^https?://').Count -gt 0
    )
}

foreach ($source in $sources.GetEnumerator()) {

    $target = Join-Path $dataDir $source.Key
    $temp = "$target.tmp"

    try {
        Write-Host "Downloading $($source.Key)..."

        Invoke-WebRequest `
            -Uri $source.Value `
            -OutFile $temp `
            -TimeoutSec 60

        if (-not (Test-Playlist $temp)) {
            throw "Invalid M3U playlist"
        }

        Move-Item $temp $target -Force

        Write-Host "Updated $($source.Key)"
    }
    catch {
        Write-Warning "Failed to update $($source.Key): $($_.Exception.Message)"

        if (Test-Playlist $target) {
            Write-Host "Using cached $($source.Key)"
        }
        else {
            Write-Warning "No valid cached source available"

            if (Test-Path $target) {
                Remove-Item $target -Force
            }
        }
    }
    finally {
        if (Test-Path $temp) {
            Remove-Item $temp -Force
        }
    }
}