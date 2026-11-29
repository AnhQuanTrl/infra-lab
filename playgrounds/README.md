# Playground templates

Each `*.yaml` here is a **custom playground manifest**. Challenges reference a
template by name (`playground: name: infra-lab-k8s-base`) and add only what is
specific to the exercise (startup files, init tasks, verification tasks).

| Template | Base | Used for |
|---|---|---|
| `infra-lab-k8s-base` | `k8s-omni` | Most k8s challenges: workloads, config, networking, debugging, security |
| `infra-lab-cli-tools` | `ubuntu-24-04` | jq / yq / awk / sed drills and challenges |

Planned: `infra-lab-k8s-multinode` (scheduling, node failures, upgrades), `infra-lab-k3s-ecosystem` (Helm, Argo CD).

## Commands

```bash
scripts/sync-playgrounds.sh                  # create missing / update existing templates
labctl playground start infra-lab-k8s-base   # try a template on its own
labctl playground manifest k8s-omni          # see what the base defines (machines, tabs, ...)
```

## Rules

- Templates install **tools and conveniences only**. Scenario state (broken
  manifests, datasets for one exercise) belongs in the challenge.
- Init tasks must be idempotent and fast (they run on every start).
- Changing a template affects every challenge that uses it. Re-test a couple of them after edits.
- Before the first `create`, compare the draft with `labctl playground manifest <base>`
  and copy over `machines`/`tabs` if they need customizing.
