# Konche

A Quickshell desktop shell for [Sophia](https://github.com/sophia-org/sophia),
built from [Omarchy](https://github.com/basecamp/omarchy)'s.

**It is early.** The bar runs on Sophia in a test machine: it draws, takes
clicks and shows the workspaces, a clock, the battery and the network connection.
The clock, audio, network and battery items open a panel below the bar. The audio panel sets the
volume if the profile allows it. A second program, `konche-launcher`, is
Omarchy's menu as Sophia's application launcher. In the bar, Omarchy's menu,
launcher and lock screen are off. None of
Omarchy's commands have stand-ins, so a widget that needs one stays empty.
Omarchy's shell is in [`omarchy/`](omarchy/UPSTREAM.md), with every change listed.

Konche (κόγχη) is Greek for a shell. It is also the half-dome over an apse:
the great dome of Hagia Sophia rests on two.

## What it is

Omarchy ships a desktop shell written in QML for
[Quickshell](https://quickshell.org): a bar with widgets and popups, a dock,
menus and more. Konche takes that shell and runs it on Sophia.

Three pieces make that work, and they stay separate:

| Piece | Where | What it holds |
| --- | --- | --- |
| The adapter | [sophia-org/quickshell](https://github.com/sophia-org/quickshell), branch `sophia` | Lets any Quickshell configuration draw and take input on Sophia. Knows nothing of Omarchy. |
| Konche | here | Omarchy's shell, followed as an upstream, with the parts that stand in for Hyprland and for Omarchy's own commands kept beside it. |
| A desktop | its own repository | Chooses Konche as its shell and configures it. |

Sophia itself contains nothing that knows of Quickshell, Omarchy or Konche.
A shell is a client of Sophia's published contracts like any other.

## Rules

**It runs wherever Sophia runs.** Nothing that only one operating system has
may sit on the path the shell needs to start. A widget whose service is
missing on a host is left out, and the rest of the shell still starts. Audio
through PipeWire, the system tray and other D-Bus services, and anything
that calls Hyprland are of that kind.

**It follows Omarchy.** Konche follows Omarchy's shell and the commands it
calls. No commands ship yet. Some depend on Linux services or Hyprland and need
adaptation for Sophia. The
[decision](docs/notes/decisions/yb6pxwaz-follow-omarchy-and-adapt-it-to-sophia-underneath.md)
has the reasons.

**Omarchy's code stays recognizable.** Changes that Sophia needs live beside
the upstream files, not inside them, so that new work in Omarchy can be
taken in. Where a file must change, the change is small and marked.

**It claims no more than it is.** Konche is not Omarchy and is not made or
endorsed by its authors. Omarchy is a whole distribution; Konche uses its
desktop shell.

## What will differ from Omarchy

Sophia tells a shell which of its items the pointer is over or pressed, and
never where the pointer is. A shell cannot read the keyboard unless the user
clicks into a field, and cannot see which windows are open unless the
desktop's profile allows it. So some of Omarchy's gestures, such as dragging
a widget to a new place, have no equivalent and will be done another way.

## Licence

Omarchy is published under the MIT licence, copyright David Heinemeier
Hansson. Its notice is in [`omarchy/LICENSE`](omarchy/LICENSE), beside its
code. Konche's own parts will carry the same licence.

## Package and settings

`nix build .#konche` gives `bin/konche`, which a Sophia desktop profile names
as its bar. It clears the environment and runs only what the package names.

It also gives `bin/konche-launcher`, for the profile's launcher. That is a
process of its own with only the menu in it, and it has no settings. It lists
the applications that Sophia names and searches them as Omarchy does. Sophia
reads the keyboard and starts the application.

A profile can also start `bin/konche-dock` as a separate revision 23
dock alongside the per-output bar. The bar starts no dock on its own.
The dock uses the installed application catalog. Use + to pin an
application on both panels for this session. A primary click asks Sophia
to start the application. A secondary click opens its menu when the
profile grants presses and a menu. With visibility and hover granted,
each panel hides when its output has an application and returns when
the pointer reaches its bottom edge.

The profile can give both the bar and the dock the same optional
`~/.config/konche/settings` file with `config`. Each reads its own settings
at startup. Choose one of these lines for the dock.

| Line | Effect on each output |
| --- | --- |
| `dock first-app` | Default. Hide when an application is visible. |
| `dock always` | Stay visible even with a maximized window. |
| `dock hidden` | Wait at the bottom edge even on an empty workspace. |
| `dock off` | Create no dock surface. |

The two auto-hide modes reveal the dock at the edge. Fullscreen and
secure covers take priority in every mode. If no packaged pin is
available in the first populated catalog, the dock adds the registered
terminal and browser where available. Unpinning either lasts for this
process, including across catalog changes. Missing pins stay in order.

Each line is a
name and a value. `timezone America/New_York` sets the clock's time zone.
Without it the clock uses the zone that Session names in
`SOPHIA_SHELL_TIME_ZONE`, and UTC when it
names none, because the sandbox hides the host's own. Settings are data: none of them is
run as a program or fetched.

By default the bar disables Omarchy's Agents panel and removes its usage
icon from every screen. Put `agent-icon on` in the settings file to use
the original panel and layout at the next login. Use `agent-icon off`
to disable both. This setting leaves Sophia's agent
access shortcut unchanged.

A packaged bar contacts nothing. The widgets that use the network are left out
of the default layout, and Sophia gives a bar no network. They need a provider
with its own permission.
