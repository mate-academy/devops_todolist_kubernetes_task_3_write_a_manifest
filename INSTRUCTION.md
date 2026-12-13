# Run the ToDo app on Docker Desktop Kubernetes

## Prerequisites

- Enable Kubernetes in Docker Desktop and start the Linux Docker engine.
- Run the commands from the repository root in PowerShell with `docker`, `kubectl`, and `curl.exe` available.
- Build the application image in Docker Desktop before applying the manifests. The Kubernetes node needs access to the local image or to the same tag on Docker Hub. It also needs access to `ikulyk404/busyboxplus:curl`. [Kubernetes image pull policies](https://kubernetes.io/docs/concepts/containers/images/)

## Build and publish the Docker image

From the root of a clean checkout of this repository, build the image using the required tag.

```powershell
docker --context desktop-linux build --tag dmytrotverdun/todoapp:3.0.0 .
```

To publish, use the `dmytrotverdun` Docker Hub account with write access to the `todoapp` repository. Create a Docker Hub personal access token with write access and enter it at the password prompt. For grading, make the repository public so the Kubernetes node can pull the image. [Docker Hub personal access tokens](https://docs.docker.com/security/access-tokens/personal-access-tokens/)

```powershell
docker login --username dmytrotverdun
docker --context desktop-linux push dmytrotverdun/todoapp:3.0.0
docker --context desktop-linux buildx imagetools inspect dmytrotverdun/todoapp:3.0.0
```

## Apply and verify the manifests

```powershell
if ((kubectl config current-context) -ne 'docker-desktop') {
    throw 'Select the docker-desktop Kubernetes context before continuing.'
}
kubectl --context docker-desktop apply -f .infrastructure/namespace.yml
kubectl --context docker-desktop apply --dry-run=server -f .infrastructure/busybox.yml -f .infrastructure/todoapp-pod.yml
kubectl --context docker-desktop apply -f .infrastructure/busybox.yml -f .infrastructure/todoapp-pod.yml
kubectl --context docker-desktop -n todoapp wait --for=condition=Ready pod/busybox pod/todoapp --timeout=120s
kubectl --context docker-desktop -n todoapp get pods -o wide
```

Both Pods should show `Running` and `1/1` Ready. The application runs SQLite migrations at startup. Its database is stored inside the container and is ephemeral.

## Test through port-forwarding

Keep this command running in one terminal.

```powershell
kubectl --context docker-desktop -n todoapp port-forward pod/todoapp 8080:8000
```

Open `http://127.0.0.1:8080/` in a browser and run these checks in a second terminal.

```powershell
curl.exe -fsS http://127.0.0.1:8080/api/todolists/
curl.exe -fsS http://127.0.0.1:8080/api/readiness/
curl.exe -fsS http://127.0.0.1:8080/api/liveness/
```

The ToDo lists API returns JSON. Readiness returns HTTP 200 with `Ready` when Django can query the ToDo list table, or HTTP 503 when the database query fails. Liveness returns HTTP 200 with `Alive` when Django can serve requests.

## Test from BusyBox

```powershell
$todoPodIp = kubectl --context docker-desktop -n todoapp get pod todoapp -o jsonpath='{.status.podIP}'
kubectl --context docker-desktop -n todoapp exec pod/busybox -- curl -fsS "http://${todoPodIp}:8000/api/todolists/"
kubectl --context docker-desktop -n todoapp exec pod/busybox -- curl -fsS "http://${todoPodIp}:8000/api/readiness/"
kubectl --context docker-desktop -n todoapp exec pod/busybox -- curl -fsS "http://${todoPodIp}:8000/api/liveness/"
```

## Troubleshoot

```powershell
kubectl --context docker-desktop -n todoapp describe pod todoapp
kubectl --context docker-desktop -n todoapp describe pod busybox
kubectl --context docker-desktop -n todoapp logs pod/todoapp
kubectl --context docker-desktop -n todoapp logs pod/todoapp --previous
kubectl --context docker-desktop -n todoapp get events --sort-by=.metadata.creationTimestamp
docker --context desktop-linux image inspect dmytrotverdun/todoapp:3.0.0
```

For `ImagePullBackOff`, check the events for the image name and registry error. If the ToDo image exists in Docker but the Kubernetes node cannot see it, make the tag available to the node or use the published Docker Hub image. For startup or readiness failures, check the application logs for migration errors and use `describe` to inspect probe failures. `logs --previous` is useful after a container restart.

Kubernetes requires Pod recreation when fields such as probes or the container command change. If a Pod with the same name already exists, check its configuration and preserve any data you need before replacing it.
