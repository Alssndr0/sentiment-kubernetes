# Sentiment Analysis API - Production-Ready Kubernetes Deployment

A production-grade sentiment analysis microservice demonstrating modern DevOps practices with FastAPI, Docker, Kubernetes (AKS), and Infrastructure as Code (Terraform). This project showcases end-to-end deployment capabilities including containerization, orchestration, autoscaling, and cloud infrastructure provisioning.

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                      Azure Cloud (AKS)                       │
│  ┌───────────────────────────────────────────────────────┐  │
│  │           Horizontal Pod Autoscaler (2-5 pods)        │  │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐   │  │
│  │  │   Pod 1     │  │   Pod 2     │  │   Pod N     │   │  │
│  │  │ ┌─────────┐ │  │ ┌─────────┐ │  │ ┌─────────┐ │   │  │
│  │  │ │FastAPI  │ │  │ │FastAPI  │ │  │ │FastAPI  │ │   │  │
│  │  │ │+        │ │  │ │+        │ │  │ │+        │ │   │  │
│  │  │ │ML Model │ │  │ │ML Model │ │  │ │ML Model │ │   │  │
│  │  │ └─────────┘ │  │ └─────────┘ │  │ └─────────┘ │   │  │
│  │  └─────────────┘  └─────────────┘  └─────────────┘   │  │
│  └─────────────────────────────────────────────────────────┘  │
│                              ▲                                │
│                              │                                │
│                   ┌──────────┴──────────┐                     │
│                   │  LoadBalancer (LB)  │                     │
│                   │    Public IP:80     │                     │
│                   └─────────────────────┘                     │
│                              ▲                                │
│  ┌───────────────────────────┴──────────────┐                │
│  │ Azure Container Registry (ACR)            │                │
│  │  - sentiment-api:v2                       │                │
│  └────────────────────────────────────────────┘               │
└─────────────────────────────────────────────────────────────┘
```

## Tech Stack

### Backend & ML
- **FastAPI** - High-performance async API framework
- **Transformers** (Hugging Face) - Pre-trained DistilBERT sentiment model
- **PyTorch** - Deep learning framework
- **Gunicorn + Uvicorn** - Production ASGI server with async workers

### Containerization & Orchestration
- **Docker** - Multi-stage builds with security best practices
- **Kubernetes (AKS)** - Azure Kubernetes Service for orchestration
- **Horizontal Pod Autoscaler** - Dynamic scaling based on CPU metrics

### Infrastructure & DevOps
- **Terraform** - Infrastructure as Code for AKS cluster provisioning
- **Azure Container Registry** - Private container image registry
- **Azure Monitor** - Centralized logging and monitoring

## Features

### Application Features
- 🎯 Real-time sentiment analysis (POSITIVE/NEGATIVE) with confidence scores
- 📊 RESTful API with automatic OpenAPI documentation
- 🏥 Health check endpoints for Kubernetes probes
- 📝 Structured logging for observability

### DevOps Features
- 🐳 **Optimized Docker Images**: Multi-stage builds, non-root user, layer caching
- ☸️ **Kubernetes Native**:
  - Rolling updates with zero downtime
  - Liveness & readiness probes
  - Resource requests/limits for optimal scheduling
  - Horizontal Pod Autoscaling (2-5 replicas, CPU-based)
- 🏗️ **Infrastructure as Code**: Terraform for reproducible cloud infrastructure
- 🔒 **Security**: Non-root containers, RBAC, managed identities
- 📈 **Production Ready**: Health checks, graceful shutdowns, proper resource management

## Project Structure

```
aks-sentiment-app/
├── docker/
│   ├── Dockerfile                    # Multi-stage Docker build
│   ├── requirements.txt              # Python dependencies
│   └── app/
│       └── main.py                   # FastAPI application
│
├── kubernetes/
│   ├── deployment.yaml               # K8s deployment with probes & resources
│   ├── service.yaml                  # LoadBalancer service
│   └── hpa.yaml                      # Horizontal Pod Autoscaler config
│
└── terraform/
    ├── main.tf                       # AKS cluster & ACR integration
    ├── variables.tf                  # Configurable parameters
    ├── outputs.tf                    # Cluster connection info
    └── versions.tf                   # Provider versions
```

## API Endpoints

### `POST /analyze`
Analyze sentiment of provided text.

**Request:**
```json
{
  "text": "I absolutely love this product! It's amazing!"
}
```

**Response:**
```json
{
  "text": "I absolutely love this product! It's amazing!",
  "sentiment": "positive",
  "confidence": 0.9998
}
```

### `GET /health`
Health check for Kubernetes probes.

### `GET /`
API status and model availability.

### `GET /docs`
Interactive OpenAPI (Swagger) documentation.

## Getting Started

### Prerequisites
- Docker
- Azure CLI
- kubectl
- Terraform
- Azure subscription

### Local Development

1. **Run with Docker:**
```bash
cd docker
docker build -t sentiment-api:local .
docker run -p 8000:8000 sentiment-api:local
```

2. **Test the API:**
```bash
curl -X POST http://localhost:8000/analyze \
  -H "Content-Type: application/json" \
  -d '{"text": "This is fantastic!"}'
```

### Production Deployment

#### 1. Provision Infrastructure with Terraform

```bash
cd terraform

# Initialize Terraform
terraform init

# Review infrastructure plan
terraform plan

# Create AKS cluster and configure ACR integration
terraform apply
```

**What Terraform provisions:**
- Azure Kubernetes Service (AKS) cluster
- Log Analytics workspace for monitoring
- Node pool with autoscaling (1-3 nodes)
- Role assignment for ACR pull permissions
- Network policies with Calico

#### 2. Build and Push Docker Image

```bash
# Login to Azure Container Registry
az acr login --name <your-acr-name>

# Build and tag image
cd docker
docker build -t <your-acr-name>.azurecr.io/sentiment-api:v2 .

# Push to ACR
docker push <your-acr-name>.azurecr.io/sentiment-api:v2
```

#### 3. Deploy to Kubernetes

```bash
# Connect to AKS cluster
az aks get-credentials --resource-group <rg-name> --name <cluster-name>

# Apply Kubernetes manifests
kubectl apply -f kubernetes/deployment.yaml
kubectl apply -f kubernetes/service.yaml
kubectl apply -f kubernetes/hpa.yaml

# Verify deployment
kubectl get pods
kubectl get svc sentiment-api

# Get external IP (may take a few minutes)
kubectl get svc sentiment-api -w
```

#### 4. Test Production Deployment

```bash
# Once LoadBalancer assigns external IP
export API_URL=http://<external-ip>

curl -X POST $API_URL/analyze \
  -H "Content-Type: application/json" \
  -d '{"text": "Kubernetes deployment is working perfectly!"}'
```

## Future Enhancements

- [ ] Implement Ingress controller for HTTPS/domain routing
- [ ] Add Prometheus/Grafana for advanced metrics
- [ ] CI/CD pipeline (GitHub Actions/Azure DevOps)
- [ ] Multi-language support with additional models
- [ ] Redis caching layer for frequent queries
- [ ] A/B testing for model versions


## License

MIT License - Feel free to use this project as a reference or starting point.

