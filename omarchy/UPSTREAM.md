# Omarchy files

Except for the changes listed below, everything in this directory is copied
unchanged from
[Omarchy](https://github.com/basecamp/omarchy), branch `quattro`, commit
`a5ff70448c7a0481b89f8b3e0070ba987bcbdc1e`, under the MIT licence in [LICENSE](LICENSE).

It is the part of Omarchy's tree that its Quickshell shell reads: `shell/`,
the default settings in `config/omarchy/shell.json`, the English strings and
locale list in `default/i18n/`, `default/splash/` and `default/omarchy/`.
Omarchy's commands in `bin/`, its themes, its other translations and the
rest of the distribution are not here.

The shell finds these files through the `OMARCHY_PATH` variable, which must
name this directory.

To take a newer Omarchy, replace these files from the new commit, change
the commit named above, make the changes below again and run
`tools/list-plugins`. Do not edit anything else here.

## Changes

- `shell/services/PluginRegistry.qml` finds plugins with Konche's
  `PluginScan.qml`, beside it. Omarchy's `scan-plugins`, a Perl script, is gone.
  It and `shell/shell.qml` no longer watch the user's plugins for edits, which
  took five commands and a permanent `inotifywait`.
- `shell/plugins/manifests.txt` lists the bundled plugins for it.
  `tools/list-plugins` writes that list, and `tools/list-plugins --check`
  fails when it is out of date.
- The power, audio and network widgets and the battery service are Konche's
  `SophiaWidget.qml` and `SophiaService.qml`, beside Omarchy's files in
  `shell/plugins/`. The four `manifest.json` files name them. They read Sophia's
  host services and start no commands. Omarchy's own files are unchanged and
  unused.
