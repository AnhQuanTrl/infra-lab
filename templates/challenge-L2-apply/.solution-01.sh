kubectl create namespace demo
kubectl -n demo create deployment api --image=nginx:1.27-alpine --replicas=3
kubectl -n demo expose deployment api --port=8080 --target-port=80
examinerctl task wait verify_deployment_ready --timeout 90s
examinerctl task wait verify_service_exposed --timeout 90s
