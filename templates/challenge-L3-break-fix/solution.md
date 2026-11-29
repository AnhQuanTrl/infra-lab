---
title: Fix the Service selector
---

The Service selected pods with `tier: front-end`, but the pods carry `tier: frontend`.
<!--more-->

**How to find it.** `kubectl -n shop get endpointslices` shows the `web` Service
has no endpoints, so the problem is the selector, not the pods or the network.
Compare `kubectl -n shop get svc web -o jsonpath='{.spec.selector}'` with
`kubectl -n shop get pods --show-labels`.

**Fix.**

```bash
kubectl -n shop patch svc web --type merge -p '{"spec":{"selector":{"app":"web","tier":"frontend"}}}'
```

**Takeaway.** "Service times out" → check endpoints first. Empty endpoints means
the selector doesn't match, or the pods aren't Ready.
