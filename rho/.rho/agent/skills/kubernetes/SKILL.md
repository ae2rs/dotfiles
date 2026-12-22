---
name: kubernetes
description: Work with Kubernetes clusters through kubectl — workloads, an object's YAML, logs and events — without reading secrets, and read-only unless the profile allows writes. Use when a task needs to see what runs in a cluster, why a pod fails, or to change what runs where that is allowed. The profile's instructions name which cluster belongs to the project.
compatibility: Requires `kubectl` on PATH. The GKE context also needs `gke-gcloud-auth-plugin` and a gcloud login.
---

# Kubernetes

The profile's instructions name the cluster: its `--context`, its
`--kubeconfig` when it is not `~/.kube/config`, and whether you may write to it.

## Rules

- Pass `--context` (and `--kubeconfig` when named) on every command. The current
  context is often a local dev cluster, so never rely on it.
- Read only by default: `get`, `describe`, `logs`, `events`, `top`. Anything that
  changes or attaches (`apply`, `delete`, `edit`, `scale`, `rollout restart`,
  `exec`, `port-forward`, `cp`) needs the user's explicit go-ahead first, unless
  the profile says the cluster is read/write.
- Never read secrets: no `get secret`, no `-o yaml` on a Secret, no
  `describe secret`, no printing environment values that come from one.

## Commands

Below, `k` stands for `kubectl --context <context> [--kubeconfig <path>]`.

- `k get namespaces`, then `k -n <ns> get deploy,sts,ds,po,svc,ingress -o wide`: what runs.
- `k -n <ns> get <kind> -o wide`: one kind's objects. `-A` is every namespace.
- `k -n <ns> get <kind> <name> -o yaml`: one object. Skip the
  `kubectl.kubernetes.io/last-applied-configuration` annotation when reading it.
- `k -n <ns> describe pod <name>`: status, restarts and the reasons for them.
- `k -n <ns> logs <pod> --all-containers --tail=200`: recent logs. `-c <container>`
  picks one, `--since=1h` bounds time, `--previous` shows the crashed instance.
- `k -n <ns> events --for=<kind>/<name>`: an object's events; `k -n <ns> events`
  for the namespace's.
- `k -n <ns> logs -f ...` and `k get -w` never end on their own: run them in the
  background and stop them when done.
