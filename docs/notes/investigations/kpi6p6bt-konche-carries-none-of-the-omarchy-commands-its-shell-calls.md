---
id: kpi6p6bt
date: 2027-01-01
kind: investigation
status: investigating
tags: [investigation, commands, settings]
---
# Konche carries none of the Omarchy commands its shell calls

## Question

On 2027-01-01 niltempus asked for this: "konche needs the omarchy commands".
Which commands are missing, what does that break, and what would have to
change before Konche could run them?

The [README](../../../README.md) now says the opposite. Its rules state that
Konche does not carry the `omarchy-*` commands over and uses Sophia's own
commands for what the shell needs. That rule stands until it is changed. See
[Open decisions](#open-decisions).

## Evidence

Two sources, both read on 2027-01-01:

- The installed Konche package of Niltempus release
  `niltempus-a084f2195fff288b394e`, with Sophia `39c4d44fd`, in one live
  session on a laptop.
- Omarchy's branch `quattro` at `a5ff70448c7a0481b89f8b3e0070ba987bcbdc1e`,
  the commit that [UPSTREAM.md](../../../omarchy/UPSTREAM.md) names.

### Commands the bar tried and could not start

Quickshell logged a failed start for these ten names in that session:

- `omarchy-agent-account-add`
- `omarchy-agent-usage-update`
- `omarchy-bar-text-color`
- `omarchy-capture-screenrecording`
- `omarchy-hw-display`
- `omarchy-monitor-state`
- `omarchy-reminder`
- `omarchy-security-passwordless-login`
- `omarchy-sudo-passwordless`
- `omarchy-theme-bg-boot-intro`

This is what one session happened to reach. Other widgets and clicks would try
others. The log was in the bar's private directory and was not kept.

### Counts and their limits

| Count | What it is | What it is not |
| --- | --- | --- |
| 781 | Entries in Omarchy's `bin/` at that commit | The number the shell needs |
| 210 | Distinct `omarchy-*` names found by a text search of the packaged QML, JavaScript and shell files | A list of commands. Some are window or message names, and some are parts of longer names. |
| 0 | Omarchy commands in the package | |

### The bar background, and the missing control

These are two separate matters.

- **The default.** `config/omarchy/shell.json` has `"background": "none"`. That
  is Omarchy's own value, and Konche has not changed it. With a wallpaper
  behind it the bar looks transparent. A command does not have to be missing
  for this to happen.
- **The control.** In Omarchy a user changes it with `omarchy bar background`
  or by double-clicking empty space in the middle of the bar, which runs
  `omarchy-bar background cycle`. Konche has no such command, so neither works.
  `omarchy-bar-text-color`, which chooses a readable text colour for a clear
  bar, is missing too.

## What stands in the way

Copying `bin/` into the package would not be enough.

1. **No saved settings.** `bin/konche.in` gives
   Quickshell a new temporary `HOME` at each start. It reads one name,
   `timezone`, from the settings file that the profile gives. A setting that
   a command changed would be lost at the next start.
2. **Launch limits.** The bar starts with a cleared environment and a fixed
   `PATH`. `QS_MAX_PROCESSES` is 2, and a protected bar has 24 tasks and no
   network. Settings are data, and none of them is run as a program.
3. **Hyprland.** `omarchy-monitor-state` asks `hyprctl` for the monitors.
   Sophia has no such program.

## Proposed groups

These are proposals. Only three commands were opened: the first part of
`omarchy-bar`, and `omarchy-monitor-state` and `omarchy-agent-usage-update`.
The other names were sorted by what they suggest, and need to be read first.

| Group | Examples | Proposal |
| --- | --- | --- |
| A. Shell settings | `omarchy-bar`, `omarchy-plugin-*` | First, once settings can be saved |
| B. Helpers | `omarchy-reminder`, `omarchy-bar-text-color`, `omarchy-agent-usage-update` | Check each for the programs, files and network it uses. The last one only calls `omarchy-agents-core`. |
| C. Tied to Hyprland | `omarchy-monitor-state`, `omarchy-hyprland-*` | Replace with a version that reads Sophia's own facts, or leave out |
| D. Changes to the system | Wi-Fi, security, updates, passwordless login | Do not run from the bar. Use a Sophia service with its own permission, as the volume does, or hide the control. |

## Open decisions

None of these is settled.

1. Does the README's rule change? Konche could carry chosen commands, offer
   Sophia versions under the same names, or keep the rule and replace each use.
2. Where do settings live, and may the bar write them, or only a program
   outside its sandbox?
3. What is the default background on Sophia?
4. Does a widget whose command is missing disappear, or stay and look
   unavailable, as the agents and monitor panels do now?

## Validation and remaining work

Nothing was changed or tested. The work is proposed as t001 to t003 in
[todo.md](../../../todo.md).

## Connections

- [Settings and commands for the bar](../plans/072ivcld-settings-and-commands-for-the-bar.md) has the scope and exit of
  each proposed task.
- [UPSTREAM.md](../../../omarchy/UPSTREAM.md) lists the widgets that Konche has
  already replaced so that they start no commands.
