---
kind: challenge

title: '__TITLE__'

description: |
  One sentence: the system to design and the main quality attribute (availability, security, ...).

categories:
  - kubernetes

tagz:
  - l4
  - design
  - __TOPIC__

difficulty: hard

createdAt: __DATE__

playground:
  name: infra-lab-k8s-base

tasks:
  # Verify only the HARD requirements here. Everything else is reviewed by
  # Claude afterwards: ask "review my L4 solution for __NAME__".
  verify_requirement_1:
    machine: dev-machine
    user: laborant
    run: |
      echo "TODO: check requirement 1"; exit 1
---

**Time box: 60 minutes.**

## Scenario

Describe the system and the context.

## Hard requirements (checked automatically)

1. ...

## Soft requirements (reviewed afterwards)

- ...

::simple-task
---
:tasks: tasks
:name: verify_requirement_1
---
#active
Checking requirement 1...

#completed
Requirement 1 met.
::

When you're done, export your manifests (`kubectl get ... -o yaml`) and ask Claude to review them.
