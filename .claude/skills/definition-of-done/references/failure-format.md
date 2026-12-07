# Failure format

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
