
# Django ToDo List — Kubernetes

## 1. Apply Kubernetes manifests

Create the namespace:

```bash
kubectl apply -f .infrastructure/namespace.yml
```

Create the BusyBox pod:

```bash
kubectl apply -f .infrastructure/busybox.yml
```

Create the ToDo application pod:

```bash
kubectl apply -f .infrastructure/todoapp-pod.yml
```

Check the pods:

```bash
kubectl get pods -n todoapp
```

## 2. Test the application using port-forward

Forward the application port:

```bash
kubectl port-forward pod/todoapp 8000:8000 -n todoapp
```

Open another terminal and check the readiness endpoint:

```bash
curl http://localhost:8000/api/health/ready/
```

Check the liveness endpoint:

```bash
curl http://localhost:8000/api/health/live/
```

Open the application in your browser:

http://localhost:8000/

## 3. Test the application using BusyBox

Get the ToDo application pod IP:

```bash
kubectl get pod todoapp -n todoapp -o wide
```

Run curl from the BusyBox pod (replace <POD_IP> with the actual pod IP):

```bash
kubectl exec busybox -n todoapp -- curl http://<POD_IP>:8000/api/health/ready/
```

Check the liveness endpoint:

```bash
kubectl exec busybox -n todoapp -- curl http://<POD_IP>:8000/api/health/live/
```

## 4. Check application logs

```bash
kubectl logs todoapp -n todoapp
```

## 5. Delete Kubernetes resources

```bash
kubectl delete -f .infrastructure/todoapp-pod.yml
kubectl delete -f .infrastructure/busybox.yml
kubectl delete -f .infrastructure/namespace.yml
```
