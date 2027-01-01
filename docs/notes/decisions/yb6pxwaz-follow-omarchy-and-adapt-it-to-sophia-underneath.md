---
id: yb6pxwaz
date: 2027-01-01
kind: adr
status: accepted
tags: [adr, upstream, commands]
---
# Follow Omarchy and adapt it to Sophia underneath

## Context

Konche took Omarchy's shell but left out the commands it calls. The README gave
that as a rule. The
[investigation](../investigations/kpi6p6bt-konche-carries-none-of-the-omarchy-commands-its-shell-calls.md) shows what it costs: widgets without
data, and settings that a user cannot change.

On 2027-01-01 niltempus set the direction: "for konche we want to take
advantage of the work omarchy is doing", and Konche "is essentially intended
to be omarchy for sophia".

## Decision

Konche follows Omarchy as its upstream for the commands as well as for the shell.

- Omarchy's work is the default. Konche leaves something out or replaces it only
  for a stated reason, such as a missing service, Sophia's permissions or another
  operating system.
- The README's rule against carrying `omarchy-*` commands ends. Its other
  rules stay: Konche runs wherever Sophia runs, Omarchy's code stays
  recognizable, and Konche does not claim to be made or endorsed by Omarchy's authors.

This decides the direction. It does not say that every command will be carried.

## Proposed way to do it

Not accepted yet. [t003](../plans/072ivcld-settings-and-commands-for-the-bar.md#t003) settles it.

1. Carry a command unchanged where it works within the bar's limits.
2. Where it needs Hyprland or a system program, replace the part underneath and
   keep the command's name, arguments and output. The shell and the other
   commands then need no change, and newer Omarchy work still fits.
3. Where the command changes the system, such as Wi-Fi or security, let it ask a
   Sophia service that has its own permission. Without that permission the
   control is hidden or looks unavailable.

## Alternatives

- **Keep the rule and replace each use in the shell.** This changes more of
  Omarchy's files, and every update would have to be merged by hand.
- **Write Sophia versions of all the commands.** This repeats work that Omarchy
  already does and keeps improving.
- **Copy all of `bin/` as it is.** Many commands need Hyprland, Arch Linux or
  administrator rights. The bar cannot give them that.

## Consequences

- Updates from Omarchy include commands, so the commit named in
  [UPSTREAM.md](../../../omarchy/UPSTREAM.md) has to cover both.
- Commands bring programs they depend on. The bar has little memory, few
  processes and no network, so some may have to run outside it.
- The commands are shell scripts for one Linux distribution. Each one that is
  carried needs a check on what it assumes, and must not be needed for the shell to start.
- Saved settings come first, because most setting commands are useless without them.

## Acceptance and connections

The direction was accepted by niltempus on 2027-01-01, in the words quoted
above. Nothing is implemented. The [plan](../plans/072ivcld-settings-and-commands-for-the-bar.md) has the tasks.
