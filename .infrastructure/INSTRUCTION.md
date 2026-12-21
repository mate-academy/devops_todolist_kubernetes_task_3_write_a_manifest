# ToDo app in Kubernetes

## Prerequisites

- A running Kubernetes cluster (Docker Desktop, minikube or kind)
- `kubectl` configured for that cluster
- The image `TU_USUARIO/todoapp:3.0.0` available on Docker Hub

## 1. Apply the manifests

The namespace must exist before the pods, so apply it first:

```bash
kubectl apply -f .infrastructure/namespace.yml
kubectl apply -f .infrastructure/busybox.yml
kubectl apply -f .infrastructure/todoapp-pod.yml
```

Check that the pods are running:

```bash
kubectl get pods -n todoapp
```

Both pods should be `Running`. The `todoapp` pod shows `1/1` in the READY column once its readiness probe passes (this can take about 10-20 seconds).

## 2. Test the app with port-forward

```bash
kubectl port-forward -n todoapp pod/todoapp 8080:8080
```

Keep this terminal open. In a second terminal run:

```bash
curl http://localhost:8080/api/ready/
curl http://localhost:8080/api/live/
```

Both endpoints should return `OK`. Stop the port-forward with Ctrl+C.

## 3. Test the app from the busyboxplus:curl container

Get the IP address of the todoapp pod (see the IP column):

```bash
kubectl get pod todoapp -n todoapp -o wide
```

Call the app from the busybox pod, replacing `<POD_IP>` with that IP:

```bash
kubectl exec -n todoapp busybox -- curl http://<POD_IP>:8080/api/ready/
kubectl exec -n todoapp busybox -- curl http://<POD_IP>:8080/api/live/
```

Both calls should return `OK`.

## 4. Cleanup

```bash
kubectl delete -f .infrastructure/
```