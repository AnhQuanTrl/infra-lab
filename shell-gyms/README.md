# Shell Gyms

Fast recall drills (jq filters, kubectl one-liners) with built-in spaced
repetition (`repetition: [1, 3, 7, 14, 30]` days).

Layout per gym (created with `labctl content create shell-gym <name> --dir shell-gyms/<name>`):

```
shell-gyms/<name>/
├── index.md       # front page + playground + repetition schedule
├── __static__/    # path.tar.gz is built by labctl from path/ — never edit by hand
└── path/          # path.yaml, NNN.module/module.md, NNN.module/NNN.unit/unit.md
```

Status: not started yet. Confirm Shell Gyms are available on your account first.
Planned: `jq-recall`, `kubectl-recall`.
