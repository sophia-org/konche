# Track work with todo.txt and zk

Konche tracks work the way Sophia does. Sophia's
[work-tracking contract](https://github.com/sophia-org/sophia/blob/master/docs/work-tracking.md)
explains the reasons and the todo.txt commands. This page holds what applies here.

## One owner for each fact

| Fact | Owner |
| --- | --- |
| Open task, lane, ID and order | `todo.md` |
| Completed task and its date | `done-YYYY-MM.md` |
| Scope and measurable exit of a task | The linked plan |
| Observations, diagnosis and limits | Investigation |
| A lasting choice and its consequences | Decision record (ADR) |
| Every change to Omarchy's files | [`omarchy/UPSTREAM.md`](../omarchy/UPSTREAM.md) |

## Task lines

`todo.md` has one todo.txt line for each task, with no headings or checklists.

- Each open task has one lane: `+critical`, `+parallel`, `+candidate` or
  `+deferred`. Only the first two have a priority, `(A)` and `(B)`.
- A candidate is a proposal. It needs to be promoted, with a measurable exit,
  before anyone implements it.
- `@planning`, `@development` or `@physical` says what kind of work it is.
- `id:` belongs to this repository and is never used again, even after the task
  is done. A new task takes the next number above every ID in `todo.md` and
  the `done-*.md` files.
- `order:` is the reviewed order. Keep the lines in that order.
- `peer:sophia/tNNN` names a paired Sophia task. Finishing one does not finish
  the other.
- One person or agent, the lead, adds and promotes rows. Others propose them.

## Commands

```sh
zk queue
zk tasks ls +candidate
zk investigate --title "Describe the question" --print-path --no-input
zk index
zk list docs/notes --broken-links
```

`zk tasks` runs the [upstream CLI](https://github.com/todotxt/todo.txt-cli) from
`~/src/todo.txt-cli/todo.sh`. Set `KONCHE_TODO_CLI` to use another copy. Both
tools are optional and only for these documents. Konche does not need them to
build or run.

Before committing a change here, run `zk index`, check for broken links and run
`git diff --check`.
