# Omarchy files

Except for the changes listed below, everything in this directory is copied
unchanged from
[Omarchy](https://github.com/basecamp/omarchy), branch `quattro`, commit
`a5ff70448c7a0481b89f8b3e0070ba987bcbdc1e`, under the MIT licence in [LICENSE](LICENSE).

It is the part of Omarchy's tree that its Quickshell shell reads: `shell/`,
the default settings in `config/omarchy/shell.json`, the logo font
`default/fonts/omarchy/omarchy.ttf` as `config/omarchy.ttf`, the English strings and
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
- The clock's `manifest.json` selects `SophiaWidget.qml` beside Omarchy's
  unchanged `BarWidget.qml`. It inherits the clock and offers `calendar` on
  that bar. A request calls the same toggle as a left click and takes no keys.
- The power, audio and network widgets and the battery service are Konche's
  `SophiaWidget.qml` and `SophiaService.qml`, beside Omarchy's files in
  `shell/plugins/`. The four `manifest.json` files name them. They read Sophia's
  host services and start no commands. Omarchy's own files are unchanged and
  unused. The three widgets open small panels with only what Sophia's services
  tell. In the audio panel a click on a slider or on its speaker or microphone
  asks for that level or a mute, if the profile has `service-actions "volume"`.
  The output has steps of 5% and the input of 10%, because Sophia takes 64 click
  targets from the bar and its panel together. For the same reason the panel
  does not list the devices. Nothing in the other two can be clicked. The network panel has the kind of
  connection and its speeds. The battery panel has the charge, what the battery
  is doing and the time left.
- `shell/Ui/qmldir` names Konche's `SophiaPanelCard.qml` as `KeyboardPanel`,
  so that every panel uses it. Omarchy's `KeyboardPanel.qml`, unchanged beside
  it, covers the whole screen, which Sophia gives no bar. Konche's opens as the
  bar's popout. It keeps the size it opens with, gets no keys and has no
  animations. Sophia allows its picture 2 MiB, which at scale 2 is less than some
  panels need. Content taller than the card is shown in pages, with two buttons.
  It dims the agents and monitor panels and takes no clicks in them, because all
  their controls call Omarchy commands.
- `shell/plugins/bar/Bar.qml` looks for what was clicked only on the bar that
  was clicked. Omarchy tells its bars apart by their place on the desktop, which
  Sophia does not give.
- The workspaces widget is Konche's `SophiaWorkspacesWidget.qml`, beside Omarchy's
  `Workspaces.qml` in `shell/plugins/bar/widgets/`. `Workspaces.manifest.json`
  names it. It shows Sophia's workspaces on the bar's own screen and starts no
  commands. Clicking the current one does not change its layout, and the wheel
  does nothing.
- `shell/launcher.qml` and `shell/plugins/menu/SophiaMenu.qml` are Konche's.
  They draw Omarchy's menu, opened at Apps, as Sophia's application launcher, in
  a process without the bar. The search is `MenuModel.js`, unchanged, with the
  same order of rows. `Menu.qml` beside it is unchanged and unused. What differs
  from it: the search has a cursor that can move, no line under a row says Apps,
  there are no icons because Sophia sends none, and nothing dims the screen. An
  application that Sophia cannot start is dimmed and cannot be selected.
- `config/omarchy/shell.json` gives the bar an `opaque` background, where Omarchy
  has `none`. Konche has no control for it yet, so a bar that is hard to read over
  a wallpaper could not be corrected.
- `config/omarchy/shell.json` turns off the plugins that a Sophia bar cannot
  serve. Sophia's own lock, launcher and window manager have some of those jobs,
  such as the lock and the menu. The rest draw windows that Sophia does not give
  a bar yet, or need programs that Konche does not carry. The keyboard layout
  is not in the bar, because its widget asks Hyprland and starts the host's Python.
- Konche's separate `shell/dock.qml` and `shell/plugins/dock/SophiaDock*`
  use Omarchy's `DockModel.js` for sizing and first-app hiding. One list
  of pins starts from the packaged dock defaults. The + menu edits that
  list for both outputs for the life of the process. Each panel uses its
  own host reveal observation and 150 ms leave timer. A secondary click
  opens the one menu. Only the adapter can turn a primary click on a
  presented application into a launch. No default command starts this
  entry point. It requires the paired Sophia dock host and adapter.
