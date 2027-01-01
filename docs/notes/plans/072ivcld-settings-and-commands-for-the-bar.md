---
id: 072ivcld
date: 2027-01-01
kind: plan
tags: [plan, settings, commands]
---
# Settings and commands for the bar

## Scope and exit

Give the user back the choices that Omarchy's commands offer, where they make
sense on Sophia. The
[investigation](../investigations/kpi6p6bt-konche-carries-none-of-the-omarchy-commands-its-shell-calls.md) has the evidence and the open decisions.

All three tasks are candidates. Each needs to be promoted before it is
implemented. Task state is only in [todo.md](../../../todo.md).

The plan is complete when a user can choose the bar's background and find it
unchanged after a new login, and when every command that the shipped layout
can reach is carried, replaced or hidden.

## Task details

### t001

**Saved settings and the background control.** Decide where settings live and
who may write them. Then add the background with Omarchy's three values,
`none`, `glassy` and `opaque`. Check first what `glassy` looks like on
Sophia, because Omarchy relies on Hyprland to blur behind it.

Keep the sandbox as it is: settings stay data, and none is run as a program.

Exit: each value that is offered is visible in a running bar and survives a
restart of the bar and a new login. An unknown value is refused with a message,
and the bar still starts.

### t002

**The default background.** Omarchy's is `none`. While there is no control,
`opaque` is the proposal, because a user cannot correct an unreadable bar. This
does not depend on t001, and can be decided again after it.

Exit: a recorded choice. If it differs from Omarchy's, the change is listed in
[UPSTREAM.md](../../../omarchy/UPSTREAM.md).

niltempus chose `opaque` on 1 January 2027. It has not been seen on a screen yet.

### t003

**Which commands.** Read each command that the shipped layout can reach, and
put it in one of the investigation's groups. The
[direction](../decisions/yb6pxwaz-follow-omarchy-and-adapt-it-to-sophia-underneath.md) is to follow Omarchy. Settle the proposed way
to do it there, and what a widget shows when its command is missing.

Exit: an accepted way to adapt commands, and a list with an outcome and a
reason for each reachable command. A session that opens every shown widget
logs no failed start of an `omarchy-*` command. Implementation tasks follow
from the list.

## Connections

- [Konche carries none of the Omarchy commands its shell calls](../investigations/kpi6p6bt-konche-carries-none-of-the-omarchy-commands-its-shell-calls.md)
