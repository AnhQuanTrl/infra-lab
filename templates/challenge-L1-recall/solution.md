---
title: Solution
---

```bash
jq -r '[.items[] | select(.status.phase != "Running") | .metadata.name] | sort | join(",")' ~/pods.json
```
<!--more-->

`[...]` collects the stream into an array so `sort` and `join` can work on it.
