# Labels

State (exactly one per issue):

| Label | Meaning | Set by |
|---|---|---|
| `status:planned` | Criteria written, ready to start | architect (via lead) |
| `status:in-progress` | Claimed and being worked on | lead, when it dispatches |
| `status:ready-for-verification` | Implementer submitted with evidence | lead, after the implementer's report |
| `status:verified-done` | Verifier returned DONE | lead, after the verifier's verdict |
| `status:blocked` | Can't proceed; reason in a `BLOCKED` comment | lead |
| `status:needs-human` | Strictly needs a human decision or approval | lead |

Other labels: `type:task`, `type:epic`, `claimed:<agent>` (for example `claimed:implementer-2`, so two agents never take the same task).

Optional: a project board grouped by `status:*` gives the human an overview. Filter by `status:needs-human` to see what is waiting on them.
