# ToDo app on Kubernetes: instructions

Written for: engineers who run the ToDo app on a Kubernetes cluster for the first time.

All manifests are in the `.infrastructure/` folder:

| File | Creates |
|------|---------|
| `namespace.yml` | Namespace `todoapp` |
| `busybox.yml` | Pod `busybox` with `ikulyk404/busyboxplus:curl` for testing |
| `todoapp-pod.yml` | Pod `todoapp` with the ToDo app and its probes |

## Prerequisites

- A running Kubernetes cluster and `kubectl` configured for it
- Docker, and a Docker Hub account

## 1. Build and push the image

Run from the repository root:

```
docker build -t mykolams9/todoapp:3.0.0 .
docker login
docker push mykolams9/todoapp:3.0.0
```

## 2. Apply the manifests

Create the namespace first. The pods live in it, so it must exist before them:

```
kubectl apply -f .infrastructure/namespace.yml
```

Then create the pods:

```
kubectl apply -f .infrastructure/todoapp-pod.yml
kubectl apply -f .infrastructure/busybox.yml
```

Check that both pods are running. `todoapp` becomes `Ready` after about 10 seconds:

```
kubectl get pods -n todoapp
```

## 3. Test the ToDo app with port-forward

Forward a local port to the pod:

```
kubectl port-forward pod/todoapp 8000:8000 -n todoapp
```

Leave this command running and open another terminal:

```
curl http://localhost:8000/api/liveness/
curl http://localhost:8000/api/readiness/
```

Both commands should return `{"status": "ok"}`. You can also open
[http://localhost:8000/api/](http://localhost:8000/api/) or
[http://localhost:8000/](http://localhost:8000/) in a browser.

Stop the port-forward with `Ctrl+C`.

## 4. Test the ToDo app from inside the cluster with busyboxplus:curl

Get the IP address of the ToDo app pod:

```
kubectl get pod todoapp -n todoapp -o wide
```

Call the endpoints from the `busybox` pod. Replace `POD_IP` with the address from the `IP` column:

```
kubectl exec -n todoapp busybox -- curl -s http://POD_IP:8000/api/liveness/
kubectl exec -n todoapp busybox -- curl -s http://POD_IP:8000/api/readiness/
```

## 5. Clean up

```
kubectl delete -f .infrastructure/busybox.yml
kubectl delete -f .infrastructure/todoapp-pod.yml
kubectl delete -f .infrastructure/namespace.yml
```
