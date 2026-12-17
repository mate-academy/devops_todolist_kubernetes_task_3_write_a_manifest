# ToDo app in Kubernetes

## Apply manifests
```
kubectl apply -f .infrastructure/namespace.yml
kubectl apply -f .infrastructure/busybox.yml
kubectl apply -f .infrastructure/todoapp-pod.yml
kubectl get pods -n todoapp
```

## Test with port-forward
```
kubectl port-forward pod/todoapp 8080:8080 -n todoapp
```
Open http://localhost:8080/api/ in a browser.
Health checks: http://localhost:8080/api/health/liveness and http://localhost:8080/api/health/readiness

## Test with busyboxplus:curl
Get the todoapp pod IP:
```
kubectl get pod todoapp -n todoapp -o wide
```
Send a request from the busybox pod (replace <POD_IP>):
```
kubectl exec busybox -n todoapp -- curl -s http://<POD_IP>:8080/api/health/liveness
kubectl exec busybox -n todoapp -- curl -s http://<POD_IP>:8080/api/health/readiness
```