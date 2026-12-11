# Datheon DevOps Internship 🚀

Hi! I'm **Mythreyan S**, a final-year CSE student. This repo is my work for the
**Datheon Cloud Infrastructure & DevOps Engineering Internship**.

I completed **3 of the 4 tasks**:

| Task | What I built | Where to look |
|------|--------------|---------------|
| 1. Docker | A small Python API + PostgreSQL + Redis, packaged with a multi-stage Dockerfile and Docker Compose | `app/`, `docker-compose.prod.yml` |
| 2. CI/CD | A GitHub Actions pipeline that tests, scans, builds and publishes the image | `.github/workflows/ci-cd.yml` |
| 3. Terraform | A cloud network (VPC, subnets, NAT, load balancer, S3) written as reusable code | `terraform/` |

---

## The idea in plain words

```
 You  ──►  API (Flask)  ──►  Redis      (fast counter)
                        └─►  PostgreSQL (permanent storage)
```

The API counts visits. Redis keeps a quick counter and PostgreSQL saves each visit.
The app is small on purpose, because the real learning is **how it is packaged,
tested, shipped and deployed**.

---

## Task 1 - Docker 🐳

**What I did**
- **Multi-stage build**: stage 1 installs packages, stage 2 copies only what is needed. Build tools stay behind, so the image is much smaller.
- **Alpine Linux** as the base image (tiny).
- **Non-root user**: the app runs as user `app`, not `root`.
- **`.dockerignore`**: keeps secrets and junk out of the image.
- **Layer caching**: `requirements.txt` is copied first, so rebuilds are fast.
- **Health checks** on the API, PostgreSQL and Redis.
- **Docker Compose** with a private network, saved volumes and passwords from `.env`.

**Run it**
```bash
cp .env.example .env            # then open .env and change the password
docker compose -f docker-compose.prod.yml up -d
docker compose -f docker-compose.prod.yml ps     # all should say "healthy"
curl localhost:8000/visit        # run it a few times and watch the numbers go up
```

**Check the size saving and security**
```bash
./scripts/compare-size.sh   # normal build vs my multi-stage build
./scripts/scan.sh           # Trivy scan for HIGH/CRITICAL problems
```

**Stop it**
```bash
docker compose -f docker-compose.prod.yml down      # keeps your data
docker compose -f docker-compose.prod.yml down -v   # also deletes saved data
```

### My results (fill these in after you run it)
| Check | Result |
|-------|--------|
| Normal image size | 1582 MB |
| My optimized image size | 106 MB |
| Size saved | 93 % (goal: more than 70%) |
| Trivy HIGH/CRITICAL issues | 0 HIGH/CRITICAL (checked by GitHub Actions) |

---

## Task 2 - CI/CD with GitHub Actions ⚙️

Every pull request and every push to `main` runs this pipeline:

```
 test (Python 3.11 + 3.12, in parallel) ─┐
 security-scan (Gitleaks + Bandit)      ─┼─►  build image ─► Trivy scan ─► push to GHCR ─► Discord message
 terraform-validate                     ─┘
```

- **test**: flake8 (code style) and pytest (unit tests).
- **security-scan**: Gitleaks finds leaked passwords/keys, Bandit finds risky Python code.
- **build-and-push**: builds the image, scans it, then pushes it to GitHub Container Registry. Each image is tagged with the **git commit SHA** and `latest`. Pull requests build and scan but never push.
- **notify**: sends pass/fail to Discord.

**Setup (one time)**
1. Push this repo to GitHub, named `Datheon_DevOps_Internship`.
2. *(Optional)* Add a repository secret `DISCORD_WEBHOOK_URL` (Settings → Secrets and variables → Actions). Without it the notify step just skips.
3. Push to `main` and watch the **Actions** tab.

---

## Task 3 - Terraform 🏗️

Terraform builds this network from code:

```
                 Internet
                    │
             [Internet Gateway]
                    │
   ┌───────── VPC 10.0.0.0/16 ─────────┐
   │  Public subnet A   Public subnet B │  ◄── Load Balancer (ALB)
   │       [NAT Gateway]                │
   │  Private subnet A  Private subnet B│  ◄── app servers (safe inside)
   └────────────────────────────────────┘
        S3 bucket (AES-256 encrypted, never public)
```

Folder layout:
```
terraform/
├── modules/vpc        network, subnets, gateways, route tables
├── modules/security   firewall rules (least privilege)
├── modules/storage    encrypted, private S3 bucket
├── modules/alb        load balancer
├── bootstrap/         creates the S3 bucket + DynamoDB table for remote state
└── main.tf ...        puts the modules together
```

**Try it for free with LocalStack** (a fake AWS on your laptop):
```bash
docker run -d --name localstack -p 4566:4566 -e LOCALSTACK_AUTH_TOKEN localstack/localstack

cd terraform/bootstrap
terraform init
terraform apply -var="use_localstack=true"          # creates the state bucket + lock table

cd ..
terraform init -backend-config=backend.localstack.hcl
terraform validate
terraform plan  -var-file=localstack.tfvars          # shows what will be created
terraform apply -var-file=localstack.tfvars
terraform destroy -var-file=localstack.tfvars        # tear everything down
```
> LocalStack now requires a free account token (Hobby plan, non-commercial use). Sign up at app.localstack.cloud, then set LOCALSTACK_AUTH_TOKEN in your terminal before starting the container: `$env:LOCALSTACK_AUTH_TOKEN="<your-token>"` (PowerShell) or `export LOCALSTACK_AUTH_TOKEN=<your-token>` (Mac/Linux).
>
> LocalStack's free version has no load balancer, so `localstack.tfvars` sets `create_alb = false`.

**On real AWS:** `terraform.tfvars.example` and `backend.hcl.example` show what to fill in. Note that the NAT Gateway costs money while it exists, so run `terraform destroy` when done.

**Security check:** `tfsec terraform/`

---

## What I learned
- Why smaller images are faster and safer, and why containers should not run as root.
- How a pipeline catches mistakes before they reach production.
- How Infrastructure as Code makes cloud setup repeatable.

## Run the tests without Docker
```bash
cd app
pip install -r requirements-dev.txt
python -m pytest -q
```
