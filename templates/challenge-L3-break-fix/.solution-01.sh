# Scripted solution, applied by scripts/test-challenge.sh inside the playground (never locally).
kubectl -n shop patch svc web --type merge -p '{"spec":{"selector":{"app":"web","tier":"frontend"}}}'
examinerctl task wait verify_service_has_endpoints --timeout 60s
examinerctl task wait verify_service_responds --timeout 90s
