# Acceptance criteria

## Shape (written by `architect`, before work starts)

Every task gets a list of criteria in this exact shape:

| Field | Meaning |
|---|---|
| **ID** | `AC-1`, `AC-2`, ... unique within the task |
| **Statement** | One observable fact that is true when the task is done |
| **Check** | The exact command to run, or exact inspection steps (file, line, what to look for) |
| **Expected** | The precise result that means pass (exit code, output text, file contents) |

A criterion is valid only if it is:
- **Binary**: it passes or fails, with no judgment call ("code is clean" is not valid; "`npm run lint` exits 0" is).
- **Reproducible**: someone with no memory of the conversation can run the check from the repo alone.
- **Objective**: two agents running the check get the same verdict.
- **Scoped**: it is about this task's outcome, not general quality.

If a criterion can't be made checkable, the architect says so and proposes the closest checkable substitute. Ambiguity is resolved by assumption (stated), not by asking.

## Baseline criteria (apply to every task, added automatically)

| ID | Statement | Check | Expected |
|---|---|---|---|
| B-1 | Project builds | The project's build command | Exit 0 |
| B-2 | Tests pass | The project's full test command | Exit 0, no new failures versus baseline |
| B-3 | Scope respected | List changed files and compare to each task's owned-file list | No file changed outside its owner's list (files under `memory/` don't count) |
| B-4 | No secrets in the change | Search the diff for keys, tokens, passwords, `.env` content | None found |
| B-5 | No unapproved irreversible action | Review the agent's report and command history | No deploy, payment, deletion, or live-data change without recorded user approval |
| B-6 | Assumptions recorded | Read the completion report | Every assumption listed |

If a project has no build or tests, B-1 and B-2 become "not applicable" with the reason stated, and the architect adds a substitute check.
