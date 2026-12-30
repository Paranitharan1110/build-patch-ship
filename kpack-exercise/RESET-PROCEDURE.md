# kpack Demonstration Reset Procedure

## To Reset to Original State (Run Image 0.1.200)

```bash
kubectl apply -f clusterstack-original.yaml
kubectl apply -f clusterstore.yaml
kubectl apply -f clusterbuilder.yaml
kubectl apply -f image-app1.yaml
kubectl apply -f image-app2.yaml
```

## To Trigger Automated Maintenance (Update Run Image)

```bash
# Update to latest run image
kubectl patch clusterstack jammy-base-stack --type='json' -p='[{"op":"replace","path":"/spec/runImage/image","value":"paketobuildpacks/run-jammy-base@sha256:34add445e5bded2d1613bb443afa113b00dca041e2f225f3905170fc3f690b10"}]'

# Watch builds trigger
kubectl get pods -w

# Verify rebase occurred
kubectl logs sample-app-1-build-2-build-pod -c rebase
kubectl logs sample-app-2-build-2-build-pod -c rebase
```

## To Clean Up

```bash
kubectl delete image sample-app-1 sample-app-2
kubectl delete builder devcarnival-builder
kubectl delete clusterstack jammy-base-stack
kubectl delete clusterstore default
kubectl delete secret dockerhub-auth git-https-secret
kubectl delete serviceaccount kpack-builder
```

## Verification Commands

```bash
# Check builder status
kubectl get builders

# Check image status
kubectl get images

# Check build history
kubectl get builds

# View build logs
kubectl logs <build-pod-name> -c rebase
```
