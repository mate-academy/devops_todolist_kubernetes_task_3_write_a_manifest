# Instruction

## Apply all manifests

```bash
kubectl apply -f .infrastructure/namespace.yml
kubectl apply -f .infrastructure/busybox.yml
kubectl apply -f .infrastructure/service.yml
kubectl apply -f .infrastructure/todoapp-pod.yml
```

## Test ToDo application using port-forward

```bash
kubectl port-forward -n todoapp pod/todoapp 8000:8080
```

Then open http://localhost:8000 in your browser.

## Test application using busyboxplus:curl

```bash
kubectl exec -it -n todoapp busybox -- curl http://todoapp.todoapp.svc.cluster.local:8080/api/liveness
kubectl exec -it -n todoapp busybox -- curl http://todoapp.todoapp.svc.cluster.local:8080/api/readiness
```
