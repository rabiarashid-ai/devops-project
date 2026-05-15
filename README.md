# NoteFlow — DevOps Pipeline Demo

A minimal note-tracking static web app built to demonstrate a complete DevOps workflow.

## Tech Stack

| Layer | Tool |
|---|---|
| Application | HTML / CSS / JS |
| Web Server | Nginx (Alpine) |
| Containerization | Docker |
| Version Control | Git + GitHub |
| CI/CD | GitHub Actions |
| Infrastructure as Code | Terraform (local provider) |

---

## Project Structure

```
devops-project/
├── app/
│   ├── index.html       # Main application page
│   ├── style.css        # Styles
│   └── app.js           # Application logic
├── terraform/
│   ├── main.tf          # Infrastructure definition
│   ├── outputs.tf       # Output values
│   └── terraform.tfvars # Variable defaults
├── .github/
│   └── workflows/
│       └── ci-cd.yml    # GitHub Actions pipeline
├── Dockerfile           # Container definition
├── nginx.conf           # Nginx server config
└── README.md
```

---

## Quick Start

### 1. Run with Docker (manual)

```bash
# Build the image
docker build -t noteflow-app .

# Run the container
docker run -d -p 8080:80 --name noteflow noteflow-app

# Open in browser
open http://localhost:8080

# Stop and remove
docker stop noteflow && docker rm noteflow
```

### 2. Deploy with Terraform

```bash
cd terraform

# Initialize providers
terraform init

# Preview changes
terraform plan

# Apply (builds image + starts container)
terraform apply

# Visit the app
open http://localhost:8080

# Tear down
terraform destroy
```

---

## CI/CD Pipeline (GitHub Actions)

The pipeline runs on every push to `main` or `dev`:

1. **Lint** — validates file structure and Dockerfile syntax
2. **Build** — builds the Docker image and runs a smoke test (curl check)
3. **Push** *(main branch only)* — pushes image to Docker Hub

To enable Docker Hub push, add these secrets to your GitHub repository:
- `DOCKER_USERNAME`
- `DOCKER_PASSWORD`

---

## Git Workflow

```bash
# Clone
git clone https://github.com/<your-username>/noteflow-devops.git
cd noteflow-devops

# Create a feature branch
git checkout -b feature/my-change

# Make changes, then commit
git add .
git commit -m "feat: describe your change"

# Push branch
git push origin feature/my-change

# Merge to main via PR
```

---

## Infrastructure (Terraform)

Uses the `null` and `local` Terraform providers — **no cloud account required**.

| Resource | Purpose |
|---|---|
| `null_resource.docker_build` | Builds Docker image |
| `null_resource.docker_run` | Starts Docker container |
| `local_file.app_config` | Generates a JSON config file |

Variables can be overridden in `terraform.tfvars` or via `-var` flags.
