# Home profile

- The home cluster is `kubectl --kubeconfig ~/.kube/little-boy.yaml --context little-boy`. Follow the `kubernetes` skill. This cluster is read/write: deploy, restart, scale and `exec` as the task needs, without asking. Make lasting changes in the repository's manifests, since the next `just k3s apply` puts those back.
