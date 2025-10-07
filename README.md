# Claude Code Isolated Agents on Kubernetes

## Phase 1 (MVP): Single Secure Pod

A production-ready, hardened Claude Code container running on Kubernetes.

### Quick Start

1. **Build & Push Image**
   ```bash
   # Replace YOUR_REG with your container registry
   docker build -t YOUR_REG/claude-sandbox:0.1 .
   docker push YOUR_REG/claude-sandbox:0.1
   ```

2. **Update k8s.yaml**
   - Replace `YOUR_REG` with your actual registry in `k8s.yaml`

3. **Deploy**
   ```bash
   kubectl apply -f k8s.yaml
   kubectl -n agents get pods
   ```

4. **Use It**
   ```bash
   # Get pod name and exec into it
   POD=$(kubectl -n agents get pod -l app=claude-mvp -o jsonpath='{.items[0].metadata.name}')
   kubectl -n agents exec -ti $POD -- bash

   # Inside the container:
   claude --help
   # or run with skip-permissions (safe inside container)
   claude --dangerously-skip-permissions
   ```

### Security Features

- **Non-root user** (UID 10001)
- **Read-only root filesystem**
- **RuntimeDefault seccomp profile**
- **All capabilities dropped**
- **Network policy** limiting egress to HTTPS only
- **Resource limits** to prevent resource exhaustion
- **Isolated workspace** with 2Gi emptyDir volume

### Next Steps (Phase 2)

Prepare for per-user isolated sessions with KEDA scale-to-zero:
- Multi-user isolation via per-user namespaces or pods
- KEDA autoscaling based on queue/HTTP triggers
- Persistent workspace volumes per user
- API gateway for session routing
