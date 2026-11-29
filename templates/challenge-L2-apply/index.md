---
kind: challenge

title: '__TITLE__'

description: |
  One sentence: what the learner will build.

categories:
  - kubernetes

tagz:
  - l2
  - __TOPIC__

difficulty: easy

createdAt: __DATE__

playground:
  name: infra-lab-k8s-base

tasks:
  verify_deployment_ready:
    machine: dev-machine
    user: laborant
    hintcheck: |
      kubectl -n demo get deploy api >/dev/null 2>&1 || echo "No Deployment named api in namespace demo yet."
    run: |
      [ "$(kubectl -n demo get deploy api -o jsonpath='{.status.readyReplicas}')" = "3" ]

  verify_service_exposed:
    needs:
      - verify_deployment_ready
    machine: dev-machine
    user: laborant
    run: |
      [ "$(kubectl -n demo get svc api -o jsonpath='{.spec.type}')" = "ClusterIP" ] || exit 1
      kubectl -n demo run probe-$RANDOM --rm -i --restart=Never --image=busybox:1.36 -- \
        wget -qO- -T 3 http://api.demo.svc.cluster.local:8080 >/dev/null
---

**Time box: 15 minutes.**

Goal and constraints only, never the steps. Example:

- Run 3 replicas of `nginx:1.27-alpine` as Deployment `api` in namespace `demo`.
- Make it reachable inside the cluster at `api.demo.svc.cluster.local:8080`.

::simple-task
---
:tasks: tasks
:name: verify_deployment_ready
---
#active
Waiting for 3 ready replicas of `api`...

#completed
The Deployment is up.
::

::simple-task
---
:tasks: tasks
:name: verify_service_exposed
---
#active
Waiting for `api` to answer on port 8080...

#completed
The Service works.
::

::hint-box
---
:summary: Hint 1
---

A Service's `port` and its `targetPort` don't have to be the same number.
::
