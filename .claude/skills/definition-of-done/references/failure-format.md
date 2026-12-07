# Failure format

A failure sent to another agent should let the receiver act without asking questions. Aim for **one line** that says what failed, where, expected versus actual, and how to see it again:

```
<ID> FAIL | <file:line or command> | expected <X>, got <Y> | rerun: <command>
```

Example:

```
AC-2 FAIL | src/orders/total.py:42 | expected total 30.00, got 0.00 (KeyError: 'qty') | rerun: pytest tests/test_total.py::test_two_items
```

Guidance:
- **Where**: the most specific `file:line` you can find, preferably the project's own code rather than library frames. If there is no location, give the command.
- **Expected versus actual**: the real values or the one most relevant error message. Trim to the key line; don't paste whole logs.
- **Advice**: skip fixes by default. A short `likely cause: ...` is fine if labeled a guess.
- **Shared cause**: list failures separately and add `same cause as <ID>`.
- **BLOCKED** uses the same shape: `<ID> BLOCKED | <command> | missing <tool or access> | rerun: <command>`.

The one-line shape is a convention that keeps hand-offs cheap. Bend it when a failure truly needs a second line.
