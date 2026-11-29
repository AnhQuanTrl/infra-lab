---
kind: challenge

title: '__TITLE__'

description: |
  One sentence: the single skill being recalled.

categories:
  - linux

tagz:
  - l1
  - __TOPIC__

difficulty: easy

createdAt: __DATE__

playground:
  name: infra-lab-cli-tools
  startupFiles:
    - path: /home/laborant/pods.json
      source: __static__/pods.json
      owner: laborant

tasks:
  verify_answer:
    run: |
      expected=$(jq -r '[.items[] | select(.status.phase != "Running") | .metadata.name] | sort | join(",")' /home/laborant/pods.json)
      got=$(tr -d '[:space:]' < /tmp/answer.txt)
      [ -n "${got}" ] && [ "${got}" = "${expected}" ]
---

**Time box: 5 minutes.**

`~/pods.json` contains the output of `kubectl get pods -o json`.
Using **one jq command**, list the names of pods that are not `Running`,
sorted, joined with commas.

::user-input-task
---
:tasks: tasks
:name: verify_answer
:destination: /tmp/answer.txt
---
#active
Paste the comma-separated list...

#completed
Correct.
::

::hint-box
---
:summary: Hint 1
---

`select()` keeps an element only if its condition is true.
::
