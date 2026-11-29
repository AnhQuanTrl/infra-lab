---
kind: challenge

title: '__TITLE__'

description: |
  One or two sentences: the symptom the learner sees, framed like a real incident.

categories:
  - kubernetes

tagz:
  - l3
  - break-fix
  - __TOPIC__

difficulty: medium

createdAt: __DATE__

playground:
  name: infra-lab-k8s-base
  startupFiles:
    - path: /opt/infra-lab/scenario   # outside $HOME so it is not in the learner's face
      source: __static__/app.tar.gz   # built by labctl from ./app on push
      extract: true
      owner: root
      machines: [dev-machine]

tasks:
  init_apply_broken_state:
    init: true
    machine: dev-machine
    user: laborant
    timeout_seconds: 120
    run: |
      kubectl apply -f /opt/infra-lab/scenario/
      kubectl -n shop rollout status deploy/web --timeout=90s

  verify_service_has_endpoints:
    machine: dev-machine
    user: laborant
    hintcheck: |
      if [ "$(kubectl -n shop get pods -l app=web --no-headers 2>/dev/null | wc -l)" -eq 0 ]; then
        echo "There are no web pods at all. Did the deployment get deleted?"
      fi
    run: |
      n=$(kubectl -n shop get endpointslices -l kubernetes.io/service-name=web \
            -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]}{"\n"}{end}' | grep -c . || true)
      [ "${n}" -ge 1 ] || { echo "Service web has no endpoints"; exit 1; }

  verify_service_responds:
    needs:
      - verify_service_has_endpoints
    machine: dev-machine
    user: laborant
    run: |
      kubectl -n shop run probe-$RANDOM --rm -i --restart=Never --image=busybox:1.36 -- \
        wget -qO- -T 3 http://web.shop.svc.cluster.local >/dev/null
---

**Time box: 30 minutes.**

Customers report that the shop's web frontend is down.
The `web` pods in the `shop` namespace are running, but requests to the `web` Service time out.

Find out why and fix it. Don't delete and recreate the Deployment.

::simple-task
---
:tasks: tasks
:name: verify_service_has_endpoints
---
#active
Waiting for the `web` Service to have endpoints...

#completed
The Service now routes to the pods.
::

::simple-task
---
:tasks: tasks
:name: verify_service_responds
---
#active
Waiting for the `web` Service to respond...

#completed
The frontend is back.
::

::hint-box
---
:summary: "Hint 1: Where to start looking"
---

A Service that doesn't respond is usually a Service with no backends. How does a Service decide which pods are its backends?
::

::hint-box
---
:summary: "Hint 2: Compare both sides"
---

Compare what the Service selects with what the pods actually carry. `kubectl get pods --show-labels` helps.
::
