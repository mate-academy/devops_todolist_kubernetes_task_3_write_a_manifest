# ToDo application in Kubernetes

Docker image: [`andriyshafran/todoapp:3.0.0`](https://hub.docker.com/r/andriyshafran/todoapp/tags)

Run all commands from the root of the repository. You need a running Kubernetes cluster and a configured `kubectl`.

## 1. Apply the manifests

Create the namespace first, because both pods are created in it:

```bash
kubectl apply -f .infrastructure/namespace.yml
kubectl apply -f .infrastructure/busybox.yml
kubectl apply -f .infrastructure/todoapp-pod.yml
```

Check the pods:

```bash
kubectl get pods -n todoapp
```

Expected result:

```
NAME      READY   STATUS    RESTARTS   AGE
busybox   1/1     Running   0          90s
todoapp   1/1     Running   0          90s
```

The `todoapp` pod stays `0/1` for about 40-50 seconds after its container starts. During this time `/api/ready` returns `503`, so `Readiness probe failed` events are expected.

To wait until the pod is ready:

```bash
kubectl wait --for=condition=Ready pod/todoapp -n todoapp --timeout=180s
```

## 2. Test the application using `port-forward`

Forward local port 8080 to the pod and leave the command running:

```bash
kubectl port-forward pod/todoapp 8080:8080 -n todoapp
```

Open in a browser:

- http://localhost:8080 - the application
- http://localhost:8080/api/ - the API

Or check the endpoints from another terminal:

```bash
curl -i http://localhost:8080/api/health
curl -i http://localhost:8080/api/ready
```

Both return `200 OK`, with the bodies `"Healthy"` and `"Ready"`. Press `Ctrl+C` to stop port forwarding.

## 3. Test the application using the `busyboxplus:curl` container

Get the IP address of the `todoapp` pod (the `IP` column):

```bash
kubectl get pod todoapp -n todoapp -o wide
```

Open a shell in the `busybox` pod:

```bash
kubectl exec -it busybox -n todoapp -- sh
```

Inside the container, replace `<TODOAPP_POD_IP>` with the IP address from the previous step:

```bash
curl http://<TODOAPP_POD_IP>:8080/api/health
curl http://<TODOAPP_POD_IP>:8080/api/ready
```

Expected responses are `"Healthy"` and `"Ready"`. Type `exit` to leave the container.

## 4. Clean up

Delete the namespace together with both pods:

```bash
kubectl delete -f .infrastructure/namespace.yml
```
