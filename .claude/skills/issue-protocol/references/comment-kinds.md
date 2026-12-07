# Comment kinds

The first line of every comment is `[agent:<name>] <KIND>`, so a human or script can filter the thread. `swarm-issue.sh post` adds the header.

| Kind | From | Contents |
|---|---|---|
| `PLAN` | architect | The plan and task breakdown |
| `DECISION` | any | Options considered, option chosen, why (3 to 5 lines) |
| `ASSUMPTION` | any | A guess made instead of asking, so a human can overrule it |
| `FINDINGS` | explorer | Answer first, then key files with line references |
| `COST` | cost-analyst | The cost table, top drivers, recommendation |
| `READY-FOR-VERIFICATION` | implementer | The completion report (see the `definition-of-done` skill) |
| `TEST-RESULT` | tester | Results; failures in the one-line failure format |
| `REVIEW` | reviewer | One-line findings |
| `VERDICT` | verifier | The verification report; failures in the one-line failure format |
| `BLOCKED` | any | What is missing and what was tried |
| `NEEDS-HUMAN` | lead | One question, batched, with the default that will be assumed |

Comments are concise. The failure format is in `.claude/skills/definition-of-done/references/failure-format.md`.
