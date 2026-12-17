# Instruction

## Apply manifests
```
kubectl apply -f .infrastructure/namespace.yml
kubectl apply -f .infrastructure/busybox.yml
kubectl apply -f .infrastructure/todoapp-pod.yml
```

## Test with port-forward
```
kubectl port-forward -n todoapp pod/todoapp 8000:8000
```
Open http://localhost:8000 in a browser.

## Test with busyboxplus:curl
```
kubectl get pod todoapp -n todoapp -o wide
kubectl exec -n todoapp -it busybox -- curl http://<todoapp-pod-ip>:8000/api/ready/
```
Replace `<todoapp-pod-ip>` with the IP from the first command.
