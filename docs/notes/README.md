# Development notes and decisions

Konche keeps its investigations, plans and decisions here as linked Markdown
files. `zk` creates, finds and connects them. Its configuration is in `.zk/`
at the repository root, and its index is local and ignored by Git.

[Todo](../../todo.md) · [Completed work](../../done.md) · [Tracking contract](../work-tracking.md)

## Notes

- [Konche carries none of the Omarchy commands its shell calls](investigations/kpi6p6bt-konche-carries-none-of-the-omarchy-commands-its-shell-calls.md): what is missing, what was seen and what is undecided.
- [Settings and commands for the bar](plans/072ivcld-settings-and-commands-for-the-bar.md): t001 to t003.
- [Follow Omarchy and adapt it to Sophia underneath](decisions/yb6pxwaz-follow-omarchy-and-adapt-it-to-sophia-underneath.md): the direction, accepted 2027-01-01.

## Choose the right record

| Kind | Use it for | Status |
| --- | --- | --- |
| Investigation | One incident, experiment or open question | `investigating`, `implemented`, `awaiting-physical-acceptance`, `closed` |
| Concept | One reusable insight, with its evidence and limits | `draft`, `established`, `superseded` |
| ADR, in `decisions/` | A lasting choice and its consequences | `proposed`, `accepted`, `rejected`, `superseded` |
| Milestone | A completion, deferral or changed exit | `draft`, `recorded` |
| Plan | Scope, dependencies and measurable exits | Task state stays in the task files |

Search before you write. Continue an existing note when the question is the
same. Keep failed ideas and the evidence against them. Keep a note's ID and
filename when its title changes, and add new notes to the list above.

The [README](../../README.md) says what Konche is and holds its rules. A note
does not change them. If the two disagree, say so and settle it.
