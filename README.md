# Wisecow – Kubernetes Deployment with CI/CD

A containerized Wisecow application deployed on Kubernetes with automated Docker image building, pushing, and continuous deployment using GitHub Actions.

## 1. Application Overview

Wisecow is a simple cow wisdom web server that generates random fortunes and displays them through a web interface.

## 2. Docker Setup

Build the image using `docker build -t wisecow:latest .`

Run the container using `docker run -d -p 4499:4499 --name wisecow wisecow:latest`

## 3. Kubernetes Deployment

Kubernetes manifests are available in the `k8s/` directory.

Deploy using `kubectl apply -f k8s/`

Verify using:
- `kubectl get deployments`
- `kubectl get pods`
- `kubectl get services`

The application runs with two replicas and is exposed through a Kubernetes Service.

## 4. CI/CD Pipeline

Workflow: `.github/workflows/docker-build-push.yml`

On every push to the main branch, GitHub Actions:
1. Checks out the repository.
2. Builds the Docker image.
3. Pushes the image to GitHub Container Registry (GHCR).
4. Tags images with latest and commit SHA.

### Continuous Deployment

After a successful build:
1. A self-hosted GitHub Actions runner executes the deployment job.
2. Kubernetes deployment is updated with the new image.
3. Rollout status is verified.

The self-hosted runner requires the local Kubernetes cluster to be running and accessible.

## 5. TLS Configuration

TLS is configured through Kubernetes Ingress using a Kubernetes TLS secret.

A self-signed certificate is used for local testing.

Example URL: `https://wisecow.local`

## 6. Bash Automation Scripts

Two scripts are included in the `scripts/` directory.

### A. System Health Monitoring

File: `scripts/system_health.sh`

Features:
- CPU utilization monitoring.
- Memory utilization monitoring.
- Disk usage monitoring.
- Running process count.
- Configurable threshold-based alerts.

Run: `./scripts/system_health.sh`

Customize thresholds:

`CPU_THRESHOLD=80 MEMORY_THRESHOLD=75 DISK_THRESHOLD=85 ./scripts/system_health.sh`

### B. Application Health Checker

File: `scripts/application_health_check.sh`

Features:
- HTTP availability checking.
- Application UP/DOWN status.
- HTTP response code reporting.
- Connection timeout handling.

Run: `./scripts/application_health_check.sh http://localhost:4499`

Successful response: HTTP 200, Status UP.

Failure response: Status DOWN with connection error.

## 7. Project Structure

- `.github/workflows/docker-build-push.yml`
- `k8s/deployment.yaml`
- `k8s/ingress.yaml`
- `scripts/system_health.sh`
- `scripts/application_health_check.sh`
- `Dockerfile`
- `wisecow.sh`
- `README.md`
- `LICENSE`

## 8. Technologies Used

- Docker
- Kubernetes
- Minikube
- GitHub Actions
- GitHub Container Registry
- Bash Scripting
- Nginx Ingress
- TLS / HTTPS

## 9. Verification

The application was verified on Minikube with two running replicas.

The CI/CD workflow successfully built and pushed a commit-tagged image and deployed it to Kubernetes.

Both automation scripts were tested for normal and failure scenarios.
