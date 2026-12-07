# Shared memory

Plain markdown files the swarm reads and writes with ordinary tools (`cat`, `grep`, `ls`). How to use them: the `shared-memory` skill.

| Path | Who writes | Holds |
|---|---|---|
| `org/` | humans only (agents read) | conventions and facts that hold across projects |
| `team/` | lead and agents, via the write script | cross-cutting context: findings, gotchas, decisions worth keeping |
| `agents/<name>/` | that agent only | its own scratchpad |

Contents of `team/` and `agents/` are gitignored by default so a public template or fork doesn't publish them. Delete those lines in `.gitignore` to version them in a private repo.
