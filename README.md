# Cloud Infrastructure Monitor

A hands-on **Cloud / DevOps portfolio project** that collects system metrics with Python, exposes them through a FastAPI application, and presents them in a browser dashboard. The project explores Docker, Microsoft Azure, Terraform, Kubernetes, and automated scaling.

> **Project status (December 2026):** The application has been developed and tested locally and in Docker, deployed to Azure Container Apps, and configured with Terraform. Kubernetes deployments, rolling updates, rollbacks, metrics collection, and CPU-based Horizontal Pod Autoscaling (HPA) have been tested **locally with Docker Desktop**. GitHub Actions CI/CD is planned and **has not been implemented yet**.

## Features

- **FastAPI backend** with dashboard, health and metrics endpoints.
- **System metrics** collected with psutil: CPU, memory, disk usage and uptime.
- **Browser dashboard** built using HTML, CSS, JavaScript and Jinja2 templates.
- **Automatic updates** approximately every two seconds and a recent CPU usage chart.
- **Docker packaging** for local and cloud execution.
- **Azure deployment** using Azure Container Registry (ACR) and Azure Container Apps (ACA).
- **Terraform configuration** for Azure infrastructure, including managed identity and AcrPull permissions.
- **Local Kubernetes setup** with Deployment, Service, and Horizontal Pod Autoscaler.
- **Practical Kubernetes testing** of replicas, rolling updates, rollbacks and CPU-triggered scaling.

## Technology stack

| Area | Technologies |
| --- | --- |
| Backend | Python, FastAPI, psutil, Jinja2 |
| Frontend | HTML, CSS, JavaScript |
| Containers | Docker |
| Cloud | Microsoft Azure, Azure Container Registry, Azure Container Apps |
| Infrastructure as Code | Terraform (AzureRM provider) |
| Orchestration | Kubernetes on Docker Desktop |
| Monitoring and scaling | Kubernetes Metrics Server, kubectl, HPA |
| Version control | Git and GitHub |
| CI/CD | GitHub Actions (**planned**) |

## Architecture

The same application can be executed in three environments:

~~~text
                  Browser Dashboard
                         |
                /, /health, /metrics
                         |
                         v
                   FastAPI API
                         |
                         v
                psutil system metrics
                         |
           +-------------+-------------+
           |             |             |
           v             v             v
      Local Python     Docker       Container image
                                       |
                            +----------+----------+
                            |                     |
                            v                     v
                   Azure Container Apps    Local Kubernetes
                            ^              (Docker Desktop)
                            |                     |
                   Azure Container Registry  Deployment + Service
                            ^                     |
                            |                    HPA
                   Managed Identity          Metrics Server
                       + AcrPull             (CPU autoscaling)
                            |
                       Log Analytics
~~~

**Important:** Azure Container Apps and local Kubernetes are **separate environments**. This project does not deploy an Azure Kubernetes Service (AKS) cluster. Terraform manages Azure infrastructure, not the local Kubernetes manifests.

## Repository structure

~~~text
cloud-infrastructure-monitor/
|-- app/
|   |-- main.py                   # FastAPI routes and dashboard
|   |-- metrics.py                # System metrics
|   |-- static/
|   |   |-- script.js             # Dashboard refresh and CPU chart
|   |   +-- style.css             # Dashboard styling
|   +-- templates/
|       +-- index.html            # HTML dashboard
|-- kubernetes/
|   |-- deployment.yaml           # Kubernetes Deployment
|   |-- service.yaml              # Kubernetes Service
|   +-- hpa.yaml                  # Horizontal Pod Autoscaler
|-- terraform/
|   |-- .terraform.lock.hcl       # Provider dependency lock
|   |-- providers.tf              # AzureRM provider
|   |-- main.tf                   # Resource group
|   |-- registry.tf               # ACR
|   |-- identity.tf               # User-assigned managed identity
|   |-- roles.tf                  # AcrPull role
|   |-- logs.tf                   # Log Analytics workspace
|   |-- environment.tf            # Container Apps Environment
|   +-- container_app.tf          # Azure Container App
|-- Dockerfile
|-- .dockerignore
|-- .gitignore
|-- requirements.txt
|-- test_server.py                # Local test script
+-- README.md
~~~

## API endpoints

| Endpoint | Purpose |
| --- | --- |
| **/** | Web monitoring dashboard |
| **/health** | Basic application health response |
| **/metrics** | Current CPU, memory, disk and uptime data |
| **/docs** | Interactive FastAPI API documentation |

The current local version of the health endpoint returns:

~~~json
{
  "status": "healthy",
  "version": "2.0"
}
~~~

The metrics endpoint exposes fields such as **cpu_percent**, **ram_percent**, **disk_percent** and **uptime_seconds**.

The health endpoint indicates that the application can respond to a request; it is not a full check of external dependencies.

## Run locally

**Requirements:** Python 3.11 or newer.

On Windows (PowerShell), from the project root:

~~~powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python -m uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
~~~

On Linux/macOS, activate the environment with **source .venv/bin/activate** instead.

Open http://127.0.0.1:8000/ for the dashboard, http://127.0.0.1:8000/health for the health check, http://127.0.0.1:8000/metrics for metrics, or http://127.0.0.1:8000/docs for the API documentation.

The reload option is intended for local development.

## Run with Docker

Build the image from the project root:

~~~powershell
docker build -t cloud-infrastructure-monitor:local .
~~~

Run the container:

~~~powershell
docker run --rm -p 8000:8000 cloud-infrastructure-monitor:local
~~~

Open http://localhost:8000/. The port mapping exposes the container's port 8000 on port 8000 of your computer.

## Local Kubernetes deployment

The Kubernetes part of this project was tested with **Docker Desktop Kubernetes**, not AKS.

The manifests under **kubernetes/** provide a Deployment, Service, and HPA. Before deploying, ensure the image referenced by the Deployment is available to the cluster and that Kubernetes Metrics Server is installed and responding.

Useful inspection commands:

~~~powershell
kubectl config current-context
kubectl get deployments
kubectl get pods
kubectl get services
kubectl get hpa
kubectl top pods
~~~

For an appropriately configured **local test cluster**, review the manifests first, then apply them:

~~~powershell
kubectl apply -f kubernetes/deployment.yaml
kubectl apply -f kubernetes/service.yaml
kubectl apply -f kubernetes/hpa.yaml
~~~

### Horizontal Pod Autoscaler (HPA)

| Setting | Tested value |
| --- | --- |
| Minimum replicas | 3 |
| Maximum replicas | 5 |
| CPU utilization target | 60% |
| CPU request per container | 50m (0.05 CPU core) |

The HPA's CPU percentage is measured against the container CPU request, **not the machine's total CPU**. A 60% target with a 50m CPU request corresponds to approximately 30m CPU consumption.

During a local CPU stress test, the HPA was observed increasing the Deployment from **3 to 4 replicas**, without a manual scaling command. Depending on sustained load and stabilization, additional scaling can occur up to the configured maximum.

To monitor changes:

~~~powershell
kubectl get hpa -w
~~~

Rolling updates and rollbacks were also tested as part of the local Kubernetes exercises.

## Microsoft Azure and Terraform

The Azure environment includes:

| Azure service | Purpose |
| --- | --- |
| Resource Group | Organizes project resources |
| Azure Container Registry (ACR) | Stores application images |
| Azure Container Apps Environment | Hosting environment |
| Azure Container App | Runs the monitoring container |
| User-Assigned Managed Identity | Azure resource identity |
| AcrPull role assignment | Allows the identity to pull images from ACR |
| Log Analytics Workspace | Supported operational logs |

An application image was built, pushed to ACR, and deployed to Azure Container Apps. The deployment uses a managed identity for image pulling. Microsoft Entra ID application authentication was also configured on the existing Azure deployment outside the FastAPI source code.

Terraform configuration lives under **terraform/** and has been exercised against an existing Azure environment. It contains environment-specific resource names and settings, so **cloning the repository does not automatically reproduce the original Azure deployment**.

### Terraform inspection

~~~powershell
cd terraform
terraform init
terraform fmt -check
terraform validate
terraform plan
~~~

Authentication, permissions, and correct Terraform state may be required for a useful plan.

**Do not run terraform apply or terraform destroy without reviewing the full plan and confirming that state is associated with the correct Azure resources.** Some resources were originally provisioned in Azure and later brought under Terraform management. A fresh state can lead Terraform to propose resource creation or changes that do not match the existing environment.

Certain resources have lifecycle protections such as **prevent_destroy**. Settings that ignore changes should be reviewed before this configuration is reused elsewhere.

Azure services may incur charges.

## Metrics accuracy and limitations

This is an educational monitoring application rather than a production-grade telemetry system.

**psutil** reads information exposed to the Python process by its execution environment. In Docker, Kubernetes or Azure Container Apps, those readings may **not accurately reflect container-only CPU, memory or disk consumption**.

For infrastructure resource monitoring, prefer Kubernetes Pod metrics (for example **kubectl top pods**) or Azure's platform metrics. Log Analytics can be used for supported logs. The browser's CPU chart shows recent API samples, not long-term stored monitoring history.

## Security notes

- Do not commit credentials, private environment files, Azure secrets, Terraform state or private variable files.
- Keep local environments and state artifacts excluded with **.gitignore** and **.dockerignore**; review changes before every public push.
- A gitignore file does not scan for secrets embedded in code or erase secrets from Git history.
- Prefer managed identities and least-privilege permissions.
- Review ACR admin access, public network access, and Azure authentication policies before any production use.
- The application health endpoint is basic and not a comprehensive readiness or infrastructure health check.
- This is a **portfolio/demo environment**, not a production-hardened monitoring stack.

## Development status

| Component | Status |
| --- | --- |
| FastAPI backend and dashboard | Implemented and tested |
| Docker packaging and execution | Implemented and tested |
| Azure Container Registry / Container Apps deployment | Implemented and tested |
| Terraform configuration for the existing Azure deployment | Implemented and exercised |
| Local Kubernetes Deployments, updates, rollbacks | Tested |
| Metrics Server and CPU-based HPA | Tested |
| GitHub Actions Continuous Integration | Planned |
| Automated Continuous Deployment to Azure | Planned |

## Next steps

1. **Continuous Integration:** Run application checks/tests and Docker builds with GitHub Actions.
2. **Continuous Deployment:** Publish versioned images to ACR and deploy new releases to Azure Container Apps using secure authentication such as OIDC.
3. **Infrastructure review:** Recheck Terraform state alignment, drift and resource security settings.
4. **Documentation and observability:** Add demo screenshots and optionally extend platform monitoring and alerting.

---

**Educational Cloud / DevOps portfolio project, built through hands-on work with Python, Docker, Azure, Terraform and Kubernetes.**
