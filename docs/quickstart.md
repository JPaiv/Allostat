# Quickstart

Two controllers want to restart different nodes in the same shard.
You will ask on behalf of both controllers and see why only one gets
permission. The nodes are fictional. Allostat records decisions and
never restarts anything.

Use an empty local Kubernetes cluster, a shell and `kubectl`. You need
permission to install resource definitions and cluster roles.

## Install the coordinator

Check that the current context points to your local cluster.

```sh
kubectl config current-context
```

The first command requires the published `v0.1.0` release. If you have
[installed from source](install.md#build-from-the-source), run only
the rollout check.

```sh
kubectl apply -f https://github.com/JPaiv/Allostat/releases/download/v0.1.0/install.yaml
kubectl -n allostat-system rollout status deployment/allostat-coordinator --timeout=180s
```

Wait for the rollout to finish before you continue.

## Limit restarts to one per shard

Create a namespace for this example. If the namespace already exists,
stop and use an empty cluster.

```sh
kubectl create namespace allostat-demo
```

The contract allows one open restart grant per value of the `shard`
label. This example only checks the budget. A real restart should also
[require fresh evidence](contracts.md#requirement) that a peer can serve.

```sh
kubectl -n allostat-demo create -f - <<'YAML'
apiVersion: allostat.io/v1alpha1
kind: Contract
metadata:
  name: restart
spec:
  action: restart
  grantTTL: 10m
  budgets:
    - label: shard
      max: 1
YAML
```

## Ask to restart node A

Wait for the upgrade controller to get a grant before you send
the second request.

```sh
kubectl -n allostat-demo create -f - <<'YAML'
apiVersion: allostat.io/v1alpha1
kind: ActionRequest
metadata:
  name: upgrade-a
spec:
  action: restart
  requester: upgrade
  target:
    name: node-a
    labels:
      shard: "1"
YAML
kubectl -n allostat-demo wait actionrequest/upgrade-a \
  --for='jsonpath={.status.decision}=Granted' --timeout=60s
```

If the wait times out, inspect the request with
`kubectl -n allostat-demo get actionrequest upgrade-a -o yaml`.
[No answer means no permission to start](no-answer.md).

## Ask to restart node B

The repair controller asks for the same shard while the first grant
is still open.

```sh
kubectl -n allostat-demo create -f - <<'YAML'
apiVersion: allostat.io/v1alpha1
kind: ActionRequest
metadata:
  name: repair-b
spec:
  action: restart
  requester: repair
  target:
    name: node-b
    labels:
      shard: "1"
YAML
kubectl -n allostat-demo wait actionrequest/repair-b \
  --for='jsonpath={.status.decision}=Refused' --timeout=60s
kubectl -n allostat-demo get actionrequests
kubectl -n allostat-demo get actionrequest repair-b -o jsonpath='{.status.reasons[0]}{"\n"}'
```

The first request shows `Granted` and a UTC deadline. The second shows
`Refused`. The reason starts with `budget shard=1 is full`. The grant
keeps its place in the budget even after the deadline passes.

## Report success and clean up

Simulate the upgrade controller reporting that node A is serving again.

```sh
kubectl -n allostat-demo patch actionrequest upgrade-a --type=merge \
  -p '{"spec":{"result":{"outcome":"Succeeded"}}}'
kubectl -n allostat-demo get actionrequests
```

The result for `upgrade-a` is now `Succeeded`. The budget is free.
The refusal for `repair-b` is final. To try again, the repair controller
must create a new request with a new name.

Delete the example namespace and its records. The coordinator stays
installed. See [Remove](install.md#remove) to uninstall it.

```sh
kubectl delete namespace allostat-demo
```
