# CLX Collision Detector

CLX Collision Detector is a FiveM admin utility for finding duplicated streamed GTA asset filenames across resources. It helps server owners and developers catch asset collisions before they cause broken interiors, missing props, invisible collisions, or unexpected map overrides.

## Ownership

This resource is owned and maintained by **Cylix Development**.

## About Cylix Development

Cylix Development creates practical FiveM resources with a focus on stable server behavior, clean user interfaces, and maintainable code. Our scripts are built for real server workflows, with attention to performance, admin tooling, and long-term readability.

## Links

Support Discord:

https://discord.gg/MrWM4RxEc2

GitHub repository:

https://github.com/Cylix-Development/clx_collisiondetector

Preview video:

https://medal.tv/games/gta-v/clips/mQnPuLDkC2gkqdmny?invite=cr-MSx1cGYsNTA3MzAxNTYz

## Features

- Admin-only NUI panel for collision scanning.
- Manual scan button, no automatic scan on resource start.
- Server-side permission checks before opening the UI and before scanning.
- Scans streamed asset and metadata folders such as `stream`, `maps`, and `data`.
- Detects duplicated GTA asset and metadata filenames, including `.ymap`, `.ydr`, `.ybn`, `.ytd`, `.ytyp`, `.meta`, and related file types.
- Search support with `*` wildcards.
- Resource filter through a custom asset dropdown.
- Extension filter through a custom file type dropdown based on `Config.Extensions`.
- Live scan progress with estimated remaining time.
- Live counters for duplicates, files scanned, and resources scanned.
- Cancel scan support from the same scan button, with partial results when the scan stops.
- In-memory last-scan cache, so admins can reopen the UI and inspect the previous scan result without scanning again.
- Per-session checklist behavior to mark duplicate groups as resolved while reviewing.
- Escrow status labels for detected files when manifest and `.fxap` information is available.
- Optimized yielding options to reduce server CPU spikes during large scans.
- GitHub release check.

## Requirements

- FiveM server artifact with Lua 5.4 enabled.
- NUI support.
- Server filesystem access through available FiveM/Lua filesystem methods.
- No database is required.

## Installation

1. Place the resource in your FiveM resources folder.
2. Use the intended resource name:

```cfg
clx_collisiondetector
```

3. Add the resource to your `server.cfg`:

```cfg
ensure clx_collisiondetector
```

4. Configure admin permissions.

## Usage

Open the admin UI in-game:

```text
/collisiondetector
```

Press `Scan` to start scanning. While a scan is running, the same button changes to `Cancel`. Canceling is requested server-side and the UI will show the partial result when the scan stops.

The UI updates progress, estimated remaining time, and counters while the scan is running. Results stay available in memory until the resource or server restarts. Reopening the UI loads the last scan report without starting a new scan.

Use the search bar to find filenames, resources, or paths. Wildcards are supported:

```text
bzzz*
*-blainebank*
```

Use the asset dropdown to filter duplicate groups by resource and the type dropdown to filter by extension. Use the `Resolved` checkbox to move reviewed duplicate groups to the bottom of the list while working through results. Resolved state is local to the current UI session and is not saved to disk.

## Permissions

Access to the UI and scan action is checked server-side.

Default accepted ACE permissions:

```cfg
add_ace group.admin clx_collisiondetector.admin allow
add_ace group.admin command.collisiondetector allow
add_ace group.admin command.clx_collisiondetector allow
```

You can also allow specific player identifiers through `Config.Ui.Admin.Identifiers`.

## Server Exports

These exports can be used from server-side admin menus or other trusted server scripts:

```lua
exports.clx_collisiondetector:OpenAdminUi(source)
exports.clx_collisiondetector:CloseAdminUi(source)
exports.clx_collisiondetector:ToggleAdminUi(source)
exports.clx_collisiondetector:ToggleAdminUi(source, true)
exports.clx_collisiondetector:ToggleAdminUi(source, false)
```

All UI actions still validate access server-side. Passing `true` or `false` to `ToggleAdminUi` forces the UI open or closed; omitting the boolean toggles the current UI state.

## Configuration

Main settings are in `config.lua`.

Useful options:

- `Config.Enabled`: enables or disables the resource.
- `Config.Ui.Enabled`: enables or disables the in-game admin UI.
- `Config.Ui.Command.Enabled`: enables or disables the chat command registration.
- `Config.Ui.Command.Name`: command used to open the UI.
- `Config.Ui.Admin.AcePermissions`: accepted ACE permissions.
- `Config.Ui.Admin.Identifiers`: optional identifier allowlist.
- `Config.ResourceStates`: resource states included in the scan.
- `Config.AssetFolders`: top-level folders to scan, such as `stream`, `maps`, and `data`.
- `Config.Extensions`: file extensions included in duplicate detection.
- `Config.ScanDelay`: optional delay before a manual scan starts.
- `Config.RootBatchSize`: how many asset roots are processed per batch.
- `Config.YieldEveryFiles`: how often the scanner yields while reading files.
- `Config.YieldEveryDirectories`: how often the scanner yields while walking directories.
- `Config.YieldEveryRoots`: how often the scanner yields between asset roots.
- `Config.YieldDelay`: optional wait between yields for slower but smoother scans.
- `Config.ProgressInterval`: minimum time between progress updates sent to the UI.

Lower batch and yield values usually reduce CPU spikes, but scans will take longer.

## Notes

- Scan results are cached in memory only.
- The cache is cleared when the resource or server restarts.
- The tool does not delete, rename, move, or modify detected asset files.
- File encryption labels are best-effort and depend on available manifest and escrow metadata.
- `.ymap`, `.ytyp`, `.ycd`, `.ytd`, and `.meta` files are hardcoded to always show as `Not encrypted`.
- Add extra metadata folders to `Config.AssetFolders` when a resource stores `.meta` files outside `stream`, `maps`, or `data`.
- Use this tool as a review helper before manually fixing asset packs.

## Support

Need help, updates, or want to report an issue?

Join the Cylix Development Discord:

https://discord.gg/MrWM4RxEc2
