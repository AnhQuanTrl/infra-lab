# Journal

One file per ISO week, e.g. `2026-W48.md`. Keep entries short:

```markdown
## 2026-11-30 · k8s-netpol-04-dns-blocked · L3 · 35 min (time box 30) · needed hint 2
- Didn't know: egress default-deny also blocks DNS (UDP/TCP 53 to kube-dns).
- Mistake: selected kube-dns by pod label in the wrong namespace — needed namespaceSelector + podSelector.
- Confidence after: 3/5 → add a variant in a week.
```

Claude reads these to decide which variants to generate.
