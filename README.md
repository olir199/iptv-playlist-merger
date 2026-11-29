# IPTV Playlist Merger

A lightweight tool for merging multiple IPTV M3U playlists
using PowerShell and GitHub Actions.

## Features

- Merge multiple M3U playlists into a single playlist.
- Configure sources without modifying code.
- Remove duplicate stream URLs.
- Preserve original channel metadata and categories.
- Automatically update the playlist daily.
- Use cached sources when downloads fail.
- Preserve the previous playlist if generation fails.
- Publish the playlist automatically via GitHub Pages.

## Use the Playlist

Add the following URL to any compatible M3U IPTV player:

https://olir199.github.io/iptv-playlist-merger/playlist.m3u

The current playlist combines sports, Russian-language
and Israeli channels.

## Create Your Own Playlist

1. Fork this repository.
2. Edit `config/sources.json` to configure your sources.
3. Enable GitHub Actions.
4. Configure GitHub Pages to use GitHub Actions.
5. Run the Update IPTV Playlist workflow.

### Configuration Example

```json
{
    "sports.m3u": "https://iptv-org.github.io/iptv/categories/sports.m3u",
    "russian.m3u": "https://iptv-org.github.io/iptv/languages/rus.m3u",
    "israel.m3u": "https://iptv-org.github.io/iptv/countries/il.m3u"
}
```

## Run Locally

Requires PowerShell 7.

```powershell
./scripts/download-playlists.ps1
./scripts/update-playlist.ps1
```

The merged playlist is saved as `playlist.m3u`.

## Technologies

- PowerShell
- GitHub Actions
- GitHub Pages
- JSON
- M3U

## Credits and Disclaimer

Playlist sources: [IPTV-org](https://github.com/iptv-org/iptv).

This project does not host or broadcast any streams.
Stream availability depends on the original providers.
Individual stream availability is not verified.