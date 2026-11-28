$files = Get-ChildItem "$PSScriptRoot/../data" -Filter "*.m3u"

$channels = foreach ($file in $files) {
    foreach ($line in Get-Content $file.FullName) {
        if ($line -match '^#EXTINF:.*tvg-id="([^"]+)"') {
            $id = $Matches[1]

            [PSCustomObject]@{
                Id   = $id
                Name = ($line -split ',', 2)[1]
            }
        }
    }
}

$channels |
    Sort-Object Id, Name -Unique |
    Export-Csv "$PSScriptRoot/../data/channels.csv" `
        -NoTypeInformation -Encoding utf8