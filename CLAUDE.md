# infra-lab: authoring rules for Claude

This repo is the user's personal practice lab. Exercises are **private iximiuz Labs
content** managed with `labctl`. You author the exercises; the user solves them.
The iximiuz authoring skills (`labctl skills install --agent claude`) define the
platform format and testing rules. Follow them. This file adds the lab's own conventions on top.

## Layout

- `playgrounds/<name>.yaml`: custom playground manifests (templates). Names are prefixed `infra-lab-`.
- `challenges/<name>/`: one folder per challenge, flat (no nesting; `labctl` expects `challenges/<name>`).
- `shell-gyms/<name>/`: recall drills with spaced repetition.
- `templates/challenge-L{1..4}-*/`: skeletons to start every new challenge from.
- `SYLLABUS.yaml`: the skill map and the user's progress. Single source of truth for "what next".
- `journal/`: the user's notes. Read it when planning variants; don't rewrite it.

## Naming

Challenge names: `<tool>-<topic>-<NN>-<slug>`, lowercase, dashes only.
Examples: `k8s-netpol-04-dns-blocked`, `jq-transform-03-group-by`.
`<topic>` matches a topic key in `SYLLABUS.yaml`. `NN` is the order within the topic.
Variants of an existing exercise: append `-v2`, `-v3`.

## Every challenge must

1. Start from the matching `templates/challenge-L<n>-*/` skeleton.
2. Use an `infra-lab-*` custom playground unless there's a reason not to (say why in a comment).
3. Front matter: `difficulty` (easy/medium/hard), `tagz` including the level (`l1`..`l4`) and the topic.
4. State the goal, constraints and a **time box** in the text. Never state the solution steps.
5. Have verification tasks that check the **end state**, not the commands typed. Accept any valid solution.
6. Use `hintcheck` for situational feedback and 2–4 `hint-box` hints that go from vague to specific.
   Hints never contain a copy-pastable full solution.
7. Ship `solution.md` (human explanation, *why* not just *what*) and `.solution-01.sh` (scripted, used for testing).
8. Ship setup artifacts (manifests, data, programs) as files under `app/` or `__static__/`, never as long inline heredocs.
9. L3 (break-fix): the init tasks create the broken state. Verify that no verification task passes right after init (baseline check).

## Definition of done (before telling the user a challenge is ready)

1. `labctl content create` (first time) + `labctl content push challenge <name> --dir challenges/<name> --force`
2. Fresh attempt → init tasks pass → no verification task passes yet → apply `.solution-01.sh` → all tasks complete.
   (`scripts/test-challenge.sh <name>` does this.)
3. `labctl challenge stop <name>`. Never `labctl playground stop`; use `destroy` for leftover playgrounds.
4. Add the challenge to its topic in `SYLLABUS.yaml` with `status: todo`.
5. Never show the solution to the user unless they ask.

## Never

- Run any script shipped in a challenge on the local machine. Only run them in playgrounds.
- Run `labctl auth login` / `logout`.
- Publish content (make it public) unless the user asks.
- Background `labctl ssh` loops or run several at once. Use `labctl playground tasks --wait` for polling.

## Working with the user

- "What next?": pick topics from `SYLLABUS.yaml` whose `requires` are all `done` and whose `confidence` is lowest or stale.
- "Review my answer": critique the approach (idiomatic alternatives, edge cases, production concerns), not only correctness.
- Weekly variants: read `journal/` + low-confidence topics, then create `-v2` variants with different data or a different failure mode.
