# Cloud Infrastructure Monitor

A small cloud infrastructure monitoring project built with **Python, FastAPI, psutil, Docker, Microsoft Azure, and Terraform**. It serves a browser dashboard that periodically fetches basic system metrics from a Python API.

> **Project status:** The application and Azure deployment have been implemented. Terraform is being added incrementally to manage existing Azure resources; it is **not yet a complete, independently deployable infrastructure configuration**.

## Features

- FastAPI backend with `/health` and `/metrics` endpoints.
- CPU, memory, and disk usage percentages and system uptime from `psutil`.
- HTML/CSS/JavaScript dashboard with status, progress indicators, and recent CPU usage history.
- Automatic metric updates every ~2 seconds from the browser.
- Dockerized application, exposed on container port `8000`.
- Deployment experience with **Azure Container Registry (ACR)** and **Azure Container Apps (ACA)**.
- Microsoft Entra ID authentication configured on the existing Azure Container App deployment (outside the current Terraform configuration).
- Initial Terraform definitions for Azure Resource Group, Container Registry, User-Assigned Managed Identity, AcrPull role assignment, Log Analytics Workspace, and a draft Container Apps Environment resource.

## Architecture

```text
Browser (HTML / CSS / JavaScript)
            |
            | GET /metrics, GET /health
            v
       FastAPI API
            |
            v
     psutil system metrics
            |
            v
        Docker image
            |
            v
Azure Container Registry (ACR)
            |
      (Managed Identity
        + AcrPull)
            v
Azure Container App (ACA) --> Log Analytics (logs)
            |
     Microsoft Entra ID
     app authentication
```

The diagram summarizes the components involved; Terraform definitions currently cover only **part** of this deployment.

## Project structure

```text
.
├── app/
│   ├── main.py                 # FastAPI routes and dashboard
│   ├── metrics.py              # psutil metrics collection
│   ├── static/
│   │   ├── script.js           # Polling and chart
│   │   └── style.css
│   └── templates/
│       └── index.html
├── terraform/
│   ├── .terraform.lock.hcl     # Provider dependency lock
│   ├── main.tf                 # Resource group
│   ├── providers.tf            # AzureRM provider
│   ├── registry.tf             # Azure Container Registry
│   ├── identity.tf             # User-assigned managed identity
│   ├── roles.tf                # AcrPull role assignment
│   └── logs.tf                 # Log Analytics workspace
├── Dockerfile
├── .dockerignore
├── .gitignore
├── requirements.txt
└── README.md
```

## Run locally

Requires Python 3.11+.

**Windows (PowerShell):**

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python -m uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

Open <http://127.0.0.1:8000/>. The endpoints are:

| Endpoint | Function |
| --- | --- |
| `/` | Browser dashboard |
| `/health` | Basic availability check (`{"status":"healthy"}`) |
| `/metrics` | CPU, RAM, disk, and uptime metrics |
| `/docs` | Interactive FastAPI API documentation |

**Linux/macOS:** activate the virtual environment with `source .venv/bin/activate` instead of the PowerShell command.

## Docker

From the repository root:

```bash
docker build -t cloud-infrastructure-monitor:local .
docker run --rm -p 8000:8000 cloud-infrastructure-monitor:local
```

Then visit <http://localhost:8000/>.

## Azure and Terraform (work in progress)

The existing deployment uses:

- **Azure Resource Group** to organize resources.
- **Azure Container Registry** to store the application image.
- **Azure Container Apps** to host the container with managed ingress and scaling.
- **User-Assigned Managed Identity + AcrPull** for pulling the image from ACR.
- **Log Analytics** for operational logs.
- **Microsoft Entra ID** for access control to the deployed web app.

Terraform files in `terraform/` currently describe **previously provisioned** resources. Existing resources are being imported into Terraform state rather than created from scratch. The **Container Apps Environment definition is prepared but not yet imported or reconciled**; the **Container App** is not yet represented. An unresolved configuration difference also remains for the Log Analytics Workspace.

**Do not run `terraform apply` against an Azure subscription without reviewing the full plan.** Terraform state is intentionally not committed; cloning this repository does not reproduce the original state or deploy the full cloud system. You will need your **own Azure subscription, authentication, and environment-specific configuration** before adopting or extending the infrastructure. Azure services may incur charges.

The infrastructure naming in the Terraform files reflects this learning deployment and should be customized for another environment.

## Metrics caveat

`psutil` reads metrics exposed by the operating system where the process executes. **When run inside Docker or Azure Container Apps, these readings must not be assumed to be accurate container-only resource usage.** Depending on the environment, host-visible and container-limited values can differ. Use Azure Monitor / Container Apps platform metrics for reliable Azure CPU and memory consumption, and use this app as a learning/demo dashboard.

Also, the `/health` endpoint currently reports application process availability, not dependency readiness.

## Security notes

- No passwords, Azure credentials, Terraform state files, or secret variable files are committed.
- `.gitignore` and `.dockerignore` keep local environments and private artifacts out of version control and build contexts, but **review changes before every public push**.
- The current `registry.tf` reflects a learning environment with ACR administrative access enabled. Review and harden registry access and other network settings before using this in production.
- Entra ID authentication for the live Azure app was configured outside Terraform; it is not implemented inside the FastAPI source code.

## Next steps

- Import and reconcile the existing Container Apps Environment, then define and import the Container App.
- Reconcile Terraform plans without changing existing cloud resources unintentionally.
- Add automated tests, GitHub Actions CI/CD, and optional Kubernetes experimentation.
- Improve the accuracy and scope of container-aware metrics.

---

**Educational / portfolio project — under active development.**
