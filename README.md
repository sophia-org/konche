# Konche

A Quickshell desktop shell for [Sophia](https://github.com/sophia-org/sophia),
built from [Omarchy](https://github.com/basecamp/omarchy)'s.

**It does not run on a desktop yet.** Omarchy's shell is here, in
[`omarchy/`](omarchy/UPSTREAM.md), with the few changes listed there. Loaded by the Sophia build of
Quickshell with no display at all, it draws its bar into a picture. Nothing
connects it to a running Sophia yet, and none of Omarchy's commands have
stand-ins, so the bar shows the empty state of every widget that asks one.

To see that much, build the `sophia` branch of
[sophia-org/quickshell](https://github.com/sophia-org/quickshell) as its
`SOPHIA.md` describes for a build without Wayland or X11, then:

```sh
mkdir -p /tmp/konche-pictures
OMARCHY_PATH=$PWD/omarchy SOPHIA_SHELL_9P_SOCKET=/nonexistent \
  QS_SOPHIA_DUMP_DIR=/tmp/konche-pictures \
  QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software \
  quickshell -p omarchy/shell
```

Each panel's newest picture appears in that directory as a PNG file.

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
that calls Hyprland are of that kind. Omarchy's `omarchy-*` commands are
shell scripts for one Linux distribution; Konche does not carry them over,
and uses Sophia's own commands for what the shell needs.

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

The profile may give the bar one settings file with `config`. Each line is a
name and a value. `timezone America/New_York` sets the clock's time zone,
which Sophia's sandbox otherwise hides. Settings are data: none of them is
run as a program or fetched.

A packaged bar contacts nothing. The widgets that use the network are left out
of the default layout, and Sophia gives a bar no network. They need a provider
with its own permission.
