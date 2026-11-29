# Challenge templates

`scripts/new-challenge.sh <L1|L2|L3|L4> <name>` copies one of these into
`challenges/<name>/` and fills in `__NAME__`, `__DATE__`.

| Template | Shape |
|---|---|
| `challenge-L1-recall` | One question, answer checked via user input or a file |
| `challenge-L2-apply` | Goal + 2–3 verification tasks on the end state |
| `challenge-L3-break-fix` | Init tasks create a broken system from `app/`; checks pass only once it's fixed |
| `challenge-L4-design` | Open goal + constraints; checks cover the hard requirements, Claude reviews the rest |

The k8s templates assume the `infra-lab-k8s-base` playground and a machine
named `dev-machine`. Confirm it with `labctl playground manifest k8s-omni`.
