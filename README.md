# Claude Code Isolated Agents on Kubernetes

## Phase 1 (MVP): Single Secure Pod

A production-ready, hardened Claude Code container running on Kubernetes.

### Quick Start

#### Local Deployment (Minikube/kind/Docker Desktop)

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

### Remote Access & Mobile Workflow

You can access your Kubernetes-hosted Claude instance from anywhere, including mobile devices:

#### Initial Setup (Computer)

1. **SSH into your Kubernetes pod from your computer**
   ```bash
   POD=$(kubectl -n agents get pod -l app=claude-mvp -o jsonpath='{.items[0].metadata.name}')
   kubectl -n agents exec -ti $POD -- bash
   ```

2. **Authenticate to Claude**
   - Run `claude` in the pod terminal
   - Open the authentication URL in your computer's browser
   - Copy the authentication code from the browser
   - Manually input the code in your pod terminal

3. **Complete the setup**
   - Once authenticated, Claude is ready to use within the pod

#### Mobile Access (via Nautik or SSH client)

After initial setup:

1. **Install an SSH/Kubernetes client on your phone** (e.g., Nautik, Termius, or Kubernetes dashboard apps)

2. **SSH into your pod from your mobile device**
   - Connect to your Kubernetes cluster
   - Exec into the Claude pod

3. **Use Claude directly from your phone**
   - Since authentication persists in the pod, you can now interact with Claude
   - No need to re-authenticate (credentials are stored in the pod's workspace)

This workflow lets you access a hosted version of Claude Code from anywhere, turning any mobile device into a portable development environment.

#### Cloud Deployment

##### Option 1: DigitalOcean Kubernetes (Simplest)

1. **Install and authenticate doctl**
   ```bash
   brew install doctl  # or download from digitalocean.com
   doctl auth init
   ```

2. **Create cluster**
   ```bash
   doctl kubernetes cluster create claude-cluster \
     --region nyc1 \
     --size s-2vcpu-4gb \
     --count 1
   ```

3. **Push image to Docker Hub**
   ```bash
   docker build -t YOUR_DOCKERHUB_USERNAME/claude-sandbox:0.1 .
   docker push YOUR_DOCKERHUB_USERNAME/claude-sandbox:0.1
   ```

4. **Update k8s.yaml with your Docker Hub image, then deploy**
   ```bash
   kubectl apply -f k8s.yaml
   kubectl -n agents get pods
   ```

##### Option 2: AWS EKS

1. **Install eksctl and configure AWS credentials**
   ```bash
   brew install eksctl  # or download from eksctl.io
   aws configure
   ```

2. **Create cluster**
   ```bash
   eksctl create cluster \
     --name claude-cluster \
     --region us-east-1 \
     --nodes 1
   ```

3. **Push to ECR**
   ```bash
   aws ecr create-repository --repository-name claude-sandbox
   aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com
   docker build -t YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/claude-sandbox:0.1 .
   docker push YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/claude-sandbox:0.1
   ```

4. **Deploy**
   ```bash
   kubectl apply -f k8s.yaml
   kubectl -n agents get pods
   ```

##### Option 3: Google GKE

1. **Install gcloud and authenticate**
   ```bash
   brew install google-cloud-sdk  # or download from cloud.google.com
   gcloud auth login
   gcloud config set project YOUR_PROJECT_ID
   ```

2. **Create cluster**
   ```bash
   gcloud container clusters create claude-cluster \
     --num-nodes=1 \
     --zone us-central1-a
   ```

3. **Push to GCR**
   ```bash
   docker build -t gcr.io/YOUR_PROJECT_ID/claude-sandbox:0.1 .
   docker push gcr.io/YOUR_PROJECT_ID/claude-sandbox:0.1
   ```

4. **Deploy**
   ```bash
   kubectl apply -f k8s.yaml
   kubectl -n agents get pods
   ```

##### Option 4: Azure AKS

1. **Install Azure CLI and login**
   ```bash
   brew install azure-cli  # or download from azure.com
   az login
   ```

2. **Create resource group and cluster**
   ```bash
   az group create --name claudeResourceGroup --location eastus
   az aks create \
     --resource-group claudeResourceGroup \
     --name claude-cluster \
     --node-count 1 \
     --generate-ssh-keys
   az aks get-credentials --resource-group claudeResourceGroup --name claude-cluster
   ```

3. **Push to ACR**
   ```bash
   az acr create --resource-group claudeResourceGroup --name yourregistry --sku Basic
   az acr login --name yourregistry
   docker build -t yourregistry.azurecr.io/claude-sandbox:0.1 .
   docker push yourregistry.azurecr.io/claude-sandbox:0.1
   ```

4. **Deploy**
   ```bash
   kubectl apply -f k8s.yaml
   kubectl -n agents get pods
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
