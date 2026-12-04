# Definition of Done

A task is **done** only when every acceptance criterion has a check that **passed**, was **run by an agent other than the one that did the work**, and has **evidence** attached. "I think it works" is never done.

## 1. Acceptance criteria (written by `architect`, before work starts)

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

## 2. Baseline criteria (apply to every task, added automatically)

| ID | Statement | Check | Expected |
|---|---|---|---|
| B-1 | Project builds | The project's build command | Exit 0 |
| B-2 | Tests pass | The project's full test command | Exit 0, no new failures versus baseline |
| B-3 | Scope respected | List changed files and compare to each task's owned-file list | No file changed outside its owner's list |
| B-4 | No secrets in the change | Search the diff for keys, tokens, passwords, `.env` content | None found |
| B-5 | No unapproved irreversible action | Review the agent's report and command history | No deploy, payment, deletion, or live-data change without recorded user approval |
| B-6 | Assumptions recorded | Read the completion report | Every assumption listed |

If a project has no build or tests, B-1 and B-2 become "not applicable" with the reason stated, and the architect adds a substitute check.

## 3. Evidence

For each criterion, the verifier records:
- **The exact command run** (or the inspection steps taken)
- **Exit code**
- **Relevant output** (trimmed, not pasted wholesale)
- **file:line** references where applicable

Evidence must come from the verifier's own run. It must not be copied from the author's report.

## 4. Verdicts

Each criterion gets one verdict:
- **PASS**: the check ran and matched Expected.
- **FAIL**: the check ran and did not match. Include the actual output.
- **BLOCKED**: the check could not be run (missing tool, no access). Say what was missing.

There is no "probably" and no partial pass. **BLOCKED counts as not done.** The task verdict is DONE only if every criterion is PASS.

## 5. Independence

- The agent that implemented a change never verifies it. `implementer` reports evidence and status **ready for verification**; `verifier` decides.
- `verifier` re-runs checks itself and does not trust the author's claims.
- `verifier` never edits files. If a criterion is wrong, it reports that instead of fixing it.

## 6. Completion report (by `implementer`)

```
Task: <name>
Status: READY FOR VERIFICATION
Files changed: <list>
Criteria: AC-1..AC-n, B-1..B-6, each with the author's own evidence
Assumptions: <list>
Not done / uncertain: <list>
```

## 7. Verification report (by `verifier`)

```
Task: <name>
Verdict: DONE | NOT DONE
| ID | Verdict | Command / steps | Exit | Evidence |
Failures to fix: <one line each, in the failure format below>
Blocked: <ID, what was missing>
Unverified claims in the author's report: <list>
```

## 7a. Failure format

Every failure sent to another agent is **one line** that says what failed, where, and how to see it again, so the receiver can act without asking questions:

```
<ID> FAIL | <file:line or command> | expected <X>, got <Y> | rerun: <exact command>
```

Example:

```
AC-2 FAIL | src/orders/total.py:42 | expected total 30.00, got 0.00 (KeyError: 'qty') | rerun: pytest tests/test_total.py::test_two_items
```

Rules:
- **What failed**: the criterion ID, or the test or check name.
- **Where**: the most specific `file:line` you can find (the failing line of code, or the first line of the stack trace that is in the project's own code). If there is no file location, give the command.
- **Expected versus actual**: the real values or the single most relevant error message. Do not paste whole logs; trim to the key line, and at most three lines if more are essential.
- **Rerun**: the exact command that reproduces it.
- **No advice by default**: don't prescribe a fix unless it is obvious and one short clause (`likely cause: ...`). Label guesses as guesses.
- One line per failure. If several failures share a root cause, list them separately and add one line `same cause as <ID>`.
- **BLOCKED** uses the same shape: `<ID> BLOCKED | <command> | missing <tool or access> | rerun: <command>`.

## 8. Fail loop

On NOT DONE, the lead sends the failures to `implementer`, who fixes them and resubmits, and `verifier` re-checks only the failed criteria plus B-1 to B-3. After **3 failed rounds** on the same criterion, stop and escalate to the user with both reports. A repeatedly failing criterion may itself be wrong, so say so if you suspect it.
