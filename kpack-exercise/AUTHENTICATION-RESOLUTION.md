# Authentication Configuration Resolution

## Problem
Initial authentication attempts failed with kpack 0.13.4 using:
- dockerconfigjson secrets with imagePullSecrets
- Registry annotations with registry-1.docker.io
- Service account secrets field
- ClusterBuilder serviceAccountRef

## Root Cause
kpack 0.13.4 requires specific secret types and annotations for registry and Git authentication:
- Docker Hub: kubernetes.io/basic-auth with kpack.io/docker=https://index.docker.io/v1/
- GitHub HTTPS: kubernetes.io/basic-auth with kpack.io/git=https://github.com

## Working Configuration

### Docker Hub Registry Secret
```yaml
apiVersion: v1
kind: Secret
metadata:
  name: dockerhub-auth
  namespace: default
  annotations:
    kpack.io/docker: https://index.docker.io/v1/
type: kubernetes.io/basic-auth
data:
  username: <base64-encoded-username>
  password: <base64-encoded-pat>
```

### GitHub HTTPS Secret
```yaml
apiVersion: v1
kind: Secret
metadata:
  name: git-https-secret
  namespace: default
  annotations:
    kpack.io/git: https://github.com
type: kubernetes.io/basic-auth
data:
  username: <base64-encoded-username>
  password: <base64-encoded-pat>
```

### Service Account
```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: kpack-builder
  namespace: default
secrets:
- name: dockerhub-auth
- name: git-https-secret
```

## Key Insights
1. Must use basic-auth type, not dockerconfigjson
2. Annotation format: kpack.io/docker=<registry-url> and kpack.io/git=<registry-url>
3. Secret must be in service account secrets field, not just imagePullSecrets
4. Service account must be referenced in Builder spec.serviceAccountName
