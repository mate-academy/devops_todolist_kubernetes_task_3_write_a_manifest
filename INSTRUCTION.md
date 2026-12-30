# ToDo app on Kubernetes

All manifests are in the `.infrastructure` folder:

| File | What it creates |
|------|-----------------|
| `namespace.yml` | The `todoapp` namespace |
| `todoapp-pod.yml` | The ToDo app pod (`volodymyrstashenko/todoapp:3.0.0`) with readiness and liveness probes |
| `busybox.yml` | A `ikulyk404/busyboxplus:curl` pod for testing from inside the cluster |

## Build and push the image (optional)

The image is already on Docker Hub. To rebuild it, run this from the repository root:

```bash
docker build -t volodymyrstashenko/todoapp:3.0.0 .
docker push volodymyrstashenko/todoapp:3.0.0
```

## Apply the manifests

Create the namespace first, then the pods:

```bash
kubectl apply -f .infrastructure/namespace.yml
kubectl apply -f .infrastructure/todoapp-pod.yml
kubectl apply -f .infrastructure/busybox.yml
```

Check that both pods are `Running` and that `todoapp` shows `1/1` in the `READY` column (this means the readiness probe passed):

```bash
kubectl get pods -n todoapp -o wide
kubectl describe pod todoapp -n todoapp   # probe results are listed under "Events"
```

## Probe endpoints

| Probe | Path | Behaviour |
|-------|------|-----------|
| Liveness | `/api/health/` | Returns `200` while the process can serve HTTP |
| Readiness | `/api/ready/` | Returns `200` when the database answers, `503` otherwise |

## Test with `port-forward`

Forward local port 8080 to the pod:

```bash
kubectl port-forward pod/todoapp 8080:8080 -n todoapp
```

Leave it running and, in another terminal, test the app:

```bash
curl http://localhost:8080/api/health/
curl http://localhost:8080/api/ready/
curl http://localhost:8080/api/
```

You can also open http://localhost:8080 in a browser to use the UI.

## Test with the `busyboxplus:curl` container

Pods have no DNS name of their own, so first get the ToDo app pod's IP address:

```bash
kubectl get pod todoapp -n todoapp -o jsonpath='{.status.podIP}'
```

Then run `curl` from the busybox pod, replacing `<POD_IP>` with that address:

```bash
kubectl exec -it busybox -n todoapp -- curl http://<POD_IP>:8080/api/health/
kubectl exec -it busybox -n todoapp -- curl http://<POD_IP>:8080/api/ready/
kubectl exec -it busybox -n todoapp -- curl http://<POD_IP>:8080/api/
```

Or do it in one step:

```bash
POD_IP=$(kubectl get pod todoapp -n todoapp -o jsonpath='{.status.podIP}')
kubectl exec -it busybox -n todoapp -- curl -s http://$POD_IP:8080/api/ready/
```

## Clean up

Deleting the namespace removes both pods:

```bash
kubectl delete -f .infrastructure/namespace.yml
```
