# issue-swarm

A template for running a team of Claude Code subagents that coordinate through GitHub issues, so a human can follow the work and the decisions. Click **Use this template** to start your own.

A small team of reusable Claude Code subagents, defined in `.claude/agents/`.

| Agent | Role | Can edit? |
|---|---|---|
| `architect` | Plans and splits work into independent tasks | No |
| `implementer` | Writes the code | Yes |
| `tester` | Writes and runs tests | Test files only |
| `reviewer` | Reviews for bugs and security | No |
| `explorer` | Fast codebase search (runs on Haiku) | No |
| `cost-analyst` | Estimates run, dependency, and effort costs; suggests cheaper options | No |
| `verifier` | Independently checks the Definition of Done and returns PASS/FAIL per criterion | No |

## Layout

```
CLAUDE.md                 short: purpose, skill pointers, gotchas
.claude/agents/           the subagents
.claude/skills/           guidance loaded only when needed
  issue-protocol/         SKILL.md, references/, assets/, scripts/swarm-issue.sh
  definition-of-done/     SKILL.md, references/, assets/
  shared-memory/          SKILL.md, scripts/mem-write.sh
memory/                   org/ (human, read-only), team/, agents/<name>/ scratchpads
.agents/skills            symlink to .claude/skills (cross-client convention)
```

## Getting started

1. Click **Use this template** on GitHub and create your own repo. **Make it private**: the issue script refuses to post to a public repo. This is a rule for working repos that hold your tasks and decisions; the template itself can be public.
2. Clone it, install the [GitHub CLI](https://cli.github.com), and run `gh auth login`.
3. From the repo root, create the labels once: `bash .claude/skills/issue-protocol/scripts/swarm-issue.sh setup-labels`. This only creates the issue labels the protocol uses (`status:planned`, `in-progress`, `ready-for-verification`, `verified-done`, `blocked`, `needs-human`, plus `type:task` and `type:epic`). It creates no issues and changes no code, it stops if the repo isn't private, and it is safe to re-run.
4. Open Claude Code in the repo folder. Agents load at session start; check that `architect`, `implementer`, `tester`, `reviewer`, `explorer`, `cost-analyst` and `verifier` are listed.
5. Give the lead a task, for example: "Add a /health endpoint to this service." It plans, opens issues, dispatches the agents and reports back.

Nothing here holds credentials. The script uses your own `gh` login.

## Use

Open Claude Code in this folder (agents load at session start), then ask the lead session, for example:

> Use the architect to plan X. Then run one implementer per task in parallel, then tester and reviewer together.

Or call one directly: `@agent-explorer where is auth handled?`

Rule of thumb: never let two implementers own the same file.

## GitHub issue protocol

Work is tracked in this repo's issues so a human can review progress and decisions. Full spec: the [issue-protocol skill](.claude/skills/issue-protocol/SKILL.md). `CLAUDE.md` points the lead session at it.

- One issue per task; `status:*` labels are the state; each agent hand-off is a comment headed `[agent:<name>] <KIND>`; decisions and assumptions are logged as they happen.
- Only the lead posts, through `.claude/skills/issue-protocol/scripts/swarm-issue.sh` (run it with `--help`). It refuses to post to a public repo or to post anything that looks like a credential.
- Irreversible actions wait for a human comment containing `APPROVED` (not starting with `[agent:`).
- Filter the board by label, for example `status:needs-human`, to see what is waiting on you.

## Definition of Done

Full spec: the [definition-of-done skill](.claude/skills/definition-of-done/SKILL.md). In short, a task is done only when every acceptance criterion has a check that passed, was run by an agent other than the one that did the work, and has evidence.

1. `architect` writes acceptance criteria: ID, runnable check, exact expected result. Baseline criteria B-1 to B-6 (build, tests, scope, no secrets, no unapproved irreversible action, assumptions recorded) always apply.
2. `implementer` builds it and submits READY FOR VERIFICATION with its own evidence. It never declares done.
3. `verifier` re-runs every check itself and returns PASS, FAIL, or BLOCKED per criterion. BLOCKED counts as not done.
4. Failures are one line each: `<ID> FAIL | <file:line or command> | expected <X>, got <Y> | rerun: <command>`, so the receiving agent knows what failed, where, and how to reproduce it without asking. The lead routes them back to `implementer`. After 3 failed rounds on the same criterion, escalate to the user.

## Autonomy

Agents decide for themselves, state their assumptions, and keep going. They ask the human only when strictly necessary (the answer isn't findable and a wrong guess is costly or irreversible, or an approval is required), batched into one question. Subagents can't message each other or the user directly, so everything flows through the lead.

The lead should:
- Answer agent questions from other agents' output first, and escalate to the human only the ones that remain.
- Route hand-offs: `reviewer` and `tester` findings go back to `implementer`, code questions go to `explorer`, design questions go to `architect`.
- Loop until done or blocked, then report once, with assumptions made and any approvals needed.

## Rules every agent follows

1. **Access only shrinks.** An agent can give up access mid-task but can't give itself more.
2. **Agents never see your keys.** They see stand-ins; a separate service adds the real keys to approved requests.
3. **Every connection is checked.** Nothing goes in or out without passing your rules.
4. **You approve what can't be undone.** Deploys, payments, deletions, and changes to live data wait for you.

These are written into each agent's prompt, which guides behavior but doesn't enforce it. The key-stand-in service and the connection checks are infrastructure outside these files. Enforce rules 1 to 3 with the tool lists in each agent's frontmatter, the sandbox, and permission settings or hooks in `.claude/settings.json`.
