# Evidence, verdicts and independence

## Evidence

For each criterion, the verifier records:
- **The exact command run** (or the inspection steps taken)
- **Exit code**
- **Relevant output** (trimmed, not pasted wholesale)
- **file:line** references where applicable

Evidence must come from the verifier's own run. It must not be copied from the author's report.

## Verdicts

- **PASS**: the check ran and matched Expected.
- **FAIL**: the check ran and did not match. Include the actual output.
- **BLOCKED**: the check could not be run (missing tool, no access). Say what was missing.

There is no "probably" and no partial pass. **BLOCKED counts as not done.** The task verdict is DONE only if every criterion is PASS.

## Independence

- The agent that implemented a change never verifies it. `implementer` reports evidence and status **ready for verification**; `verifier` decides.
- `verifier` re-runs checks itself and does not trust the author's claims.
- `verifier` never edits files. If a criterion is wrong, it reports that instead of fixing it.
