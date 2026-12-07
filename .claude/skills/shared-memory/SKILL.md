---
name: shared-memory
description: Shared markdown memory for the swarm in memory/. Holds read-only org conventions, team context, and a scratchpad per agent. Use when you need background that earlier work or the team recorded, or when you want to leave a note for later work. Covers the hash-checked write script.
---

# Shared memory

Memory is plain markdown under `memory/`. Read it with `ls`, `cat` and `grep`; there is no memory API.

| Path | Write access | Use for |
|---|---|---|
| `memory/org/` | none for agents (a human edits it) | conventions and facts that hold across projects |
| `memory/team/` | lead and agents | cross-cutting context: gotchas, findings and decisions worth keeping |
| `memory/agents/<your-name>/` | you only | your own scratchpad |

Read `org/` and `team/` when a task touches something they may cover. Search first (`grep -ril <topic> memory/`) instead of reading everything.

## Writing

Write only what a later run would otherwise have to rediscover, and keep each file short and on one topic. Don't copy what lives in the code, the issues or `CLAUDE.md`, and never store secrets. Don't hand-write memories into `CLAUDE.md`.

Several agents may run in parallel, so writes are hash-checked. The script is a small helper, not a memory API:

```bash
M=.claude/skills/shared-memory/scripts/mem-write.sh
h=$($M hash team/gotchas.md)              # "none" if the file doesn't exist yet
cat memory/team/gotchas.md                # read it
# draft the full new content in a scratchpad file, then:
$M write team/gotchas.md "$h" /path/to/new.md <agent> <session> "<why>"
```

- `<session>` is any id that lets a human trace the run, such as the issue number.
- Every write is logged with who, what and which session in `memory/.log`, and the previous version is kept in `memory/.history/`.
- Exit code 2 means someone else changed the file since you took the hash. Re-read, merge their change with yours, and retry.
- `--help` prints usage.

Memory files are not source files, so they sit outside a task's owned-file list and the B-3 scope check.
