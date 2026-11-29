# infra-lab

Personal, hands-on practice for infrastructure tools (Kubernetes, jq, and more),
built as **private content on [iximiuz Labs](https://labs.iximiuz.com)**.

Exercises are iximiuz *challenges*: each one runs in a real VM with automatic,
live verification. Claude authors them, proves they are solvable in a live
playground, and you solve them in the browser.

## How it works

| Layer | Folder | What it is |
|---|---|---|
| Templates | `playgrounds/` | Custom playground manifests: reusable environments (tools, aliases, datasets) |
| Exercises | `challenges/` | One folder per challenge: task, init tasks that set up the scenario, verification tasks |
| Drills | `shell-gyms/` | Fast recall drills with built-in spaced repetition |
| Plan | `SYLLABUS.yaml` | Skill map: domains → topics → challenges, prerequisites, progress |
| Notes | `journal/` | What you got wrong and what you didn't know, per week |

Challenges reference a template by name (`playground: name: infra-lab-k8s-base`)
and only add what is specific to the exercise.

## Levels

| Level | Type | Example |
|---|---|---|
| L1 | Recall: one command or flag | Print all pod names with jq |
| L2 | Apply: a few steps toward one goal | Expose a deployment and restrict access to it |
| L3 | Break-fix: find the cause in a broken system | Pods can't resolve DNS after a policy change |
| L4 | Design: open-ended task with constraints | Make this app highly available and secure |

## Prerequisites

```bash
curl -sf https://labs.iximiuz.com/cli/install.sh | sh   # or: brew install labctl
labctl auth login
labctl skills install --agent claude                      # iximiuz authoring skills for Claude
```

## Common commands

```bash
scripts/sync-playgrounds.sh                         # create/update all templates
scripts/new-challenge.sh L3 k8s-netpol-04-dns-blocked   # scaffold from a template
scripts/test-challenge.sh k8s-netpol-04-dns-blocked     # start → solve → verify → stop
labctl content push challenge <name> --dir challenges/<name> --force
labctl challenge start <name>                        # solve it yourself
python3 scripts/lint.py                              # static checks (also runs in CI)
```

## Workflow

1. Pick the next topic from `SYLLABUS.yaml` (or ask Claude: "what should I practice next?").
2. Claude authors the challenge, pushes it, and tests it with `.solution-01.sh` in a live playground.
3. You solve it on iximiuz Labs. Checks and hints update live.
4. Log mistakes in `journal/`, update `status`/`confidence` in `SYLLABUS.yaml`.
5. Weekly: ask Claude for variants of low-confidence topics.
