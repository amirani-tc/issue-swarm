---
name: definition-of-done
description: When a swarm task counts as done. Defines acceptance criteria (AC-n) and baseline criteria (B-1 to B-6), independent verification with PASS/FAIL/BLOCKED verdicts, the completion and verification report formats, and the one-line failure format. Use when writing acceptance criteria, submitting work for verification, verifying a task, or reporting failures.
---

# Definition of Done

A task is **done** only when every acceptance criterion has a check that **passed**, was **run by an agent other than the one that did the work**, and has **evidence** attached. "I think it works" is never done.

## Who does what

- `architect` writes the criteria before work starts. Shape and validity rules: [references/acceptance-criteria.md](references/acceptance-criteria.md).
- `implementer` builds it, runs each check as it works, and submits a completion report with status READY FOR VERIFICATION. It never declares done. Format: [assets/completion-report.md](assets/completion-report.md).
- `verifier` re-runs every check itself and decides. It never edits files; if a criterion is wrong, it reports that. Format: [assets/verification-report.md](assets/verification-report.md). Evidence and verdict rules: [references/evidence-and-verdicts.md](references/evidence-and-verdicts.md).
- Failures sent to another agent should be short and reproducible; the convention is in [references/failure-format.md](references/failure-format.md).

## Verdicts

Each criterion is PASS, FAIL or BLOCKED. No "probably", no partial pass. BLOCKED counts as not done. The task is DONE only if every criterion is PASS.

## Fail loop

On NOT DONE, the lead sends the failures to `implementer`, who fixes and resubmits. `verifier` re-checks only the failed criteria plus B-1 to B-3. After about three failed rounds on the same criterion, stop and escalate to the user with both reports. A repeatedly failing criterion may itself be wrong, so say so if you suspect it.
