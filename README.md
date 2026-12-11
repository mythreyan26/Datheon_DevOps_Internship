# Datheon DevOps Internship 🚀

Hi! I'm **Mythreyan S**, a final-year CSE student. This repo is my work for the
**Datheon Cloud Infrastructure & DevOps Engineering Internship**.

I completed **3 of the 4 tasks**:

| Task | What I built | Where to look |
|------|--------------|---------------|
| 1. Docker | A small Python API + PostgreSQL + Redis, packaged with a multi-stage Dockerfile and Docker Compose | [`task1-docker/`](task1-docker/) |
| 2. CI/CD | A GitHub Actions pipeline that tests, scans, builds and publishes the image | [`task2-cicd/`](task2-cicd/), [`.github/workflows/ci-cd.yml`](.github/workflows/ci-cd.yml) |
| 3. Terraform | A cloud network (VPC, subnets, NAT, load balancer, S3) written as reusable code | [`task3-terraform/`](task3-terraform/) |

---

## The idea in plain words

```
 You  ──►  API (Flask)  ──►  Redis      (fast counter)
                        └─►  PostgreSQL (permanent storage)
```

The API counts visits. Redis keeps a quick counter and PostgreSQL saves each visit.
The app is small on purpose, because the real learning is **how it is packaged,
tested, shipped and deployed**.

See [`task1-docker/README.md`](task1-docker/README.md) for the measured image sizes and Trivy scan results.

---

## What I learned
- Why smaller images are faster and safer, and why containers should not run as root.
- How a pipeline catches mistakes before they reach production.
- How Infrastructure as Code makes cloud setup repeatable.

## Demo video
Coming soon (walkthrough script in [`docs/LINKEDIN_WALKTHROUGH.md`](docs/LINKEDIN_WALKTHROUGH.md)).
