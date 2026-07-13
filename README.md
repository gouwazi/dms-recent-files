# Recent Files for DankMaterialShell

A launcher plugin that brings XDG recent files into DankMaterialShell's unified
search. It works without a trigger prefix, so recent files appear alongside apps
and other results in the launcher's **All** tab.

![Recent Files search result](screenshot.png)

## Features

- Searches file names and full paths
- Sorts results by the latest XDG visit or modification timestamp
- Shows up to 12 matching results
- Opens files and directories with their default application
- Watches the XDG recent-files database for changes
- Has no external runtime dependencies

## Requirements

- DankMaterialShell 1.5.0 or newer
- Quickshell 0.3.0 or newer
- Applications that write recent items to the XDG recent-files database

The plugin reads `$XDG_DATA_HOME/recently-used.xbel`, falling back to
`~/.local/share/recently-used.xbel`. It does not upload or transmit this data.

## Installation

Clone the repository into the DMS plugin directory:

```bash
git clone https://github.com/gouwazi/dms-recent-files.git \
  ~/.config/DankMaterialShell/plugins/RecentFiles
```

Then enable **Recent Files** in **DMS Settings > Plugins**. In
**DMS Settings > Launcher**, allow the plugin to appear without a trigger.

To load it from the command line after DMS discovers the directory:

```bash
dms ipc call plugins enable recentFiles
```

## Usage

Open the DMS launcher and search normally in the **All** tab. No prefix is
required. With an empty query, the plugin offers the most recently used files.

Only applications that update the XDG recent-files database contribute entries.
The plugin does not infer recent usage from filesystem access times.

## License

MIT
