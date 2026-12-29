# Run the ToDo app on Kubernetes

## Apply the manifests

```sh
kubectl apply -f .infrastructure/namespace.yml
kubectl apply -f .infrastructure/busybox.yml
kubectl apply -f .infrastructure/todoapp-pod.yml
kubectl get pods -n todoapp
```

## Test with port-forward

```sh
kubectl port-forward -n todoapp pod/todoapp 8000:8000
```

In another terminal, open `http://127.0.0.1:8000/` or check the probes:

```sh
curl -i http://127.0.0.1:8000/api/liveness/
curl -i http://127.0.0.1:8000/api/readiness/
```

## Test from the busyboxplus pod

```sh
TODOAPP_IP=$(kubectl get pod todoapp -n todoapp -o jsonpath='{.status.podIP}')
kubectl exec -n todoapp busyboxplus -- curl -i "http://${TODOAPP_IP}:8000/"
kubectl exec -n todoapp busyboxplus -- curl -i "http://${TODOAPP_IP}:8000/api/liveness/"
kubectl exec -n todoapp busyboxplus -- curl -i "http://${TODOAPP_IP}:8000/api/readiness/"
```

Readiness returns `503` during the first 40 seconds after app startup, then `200`.
