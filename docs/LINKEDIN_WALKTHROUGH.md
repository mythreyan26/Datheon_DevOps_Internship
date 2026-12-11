# LinkedIn walkthrough (3-5 minutes)

## Video script
1. **Intro (15s):** "Hi, I'm Mythreyan. This is my Datheon DevOps internship project: Docker, CI/CD and Terraform."
2. **Task 1 (90s):** Show `task1-docker/app/Dockerfile` (two stages, non-root user, healthcheck). From `task1-docker/`, run `docker compose -f docker-compose.prod.yml up -d`, show `docker compose -f docker-compose.prod.yml ps` all healthy, hit `/visit`. Show the size comparison and Trivy result.
3. **Task 2 (60s):** Show `.github/workflows/ci-cd.yml`, then the green run in the Actions tab and the image in GHCR with its commit-SHA tag. Show the Discord message.
4. **Task 3 (60s):** Show the `task3-terraform/modules/` folders, run `terraform plan`, explain the diagram from the README.
5. **Outro (15s):** What you learned and what you want to learn next (Kubernetes).

## Post text (edit with your real numbers)
> Just finished my DevOps internship project with @Datheon! 🚀
>
> 🐳 Docker: multi-stage build, non-root user, health checks. Image shrunk by __% (___ MB → ___ MB)
> ⚙️ CI/CD: GitHub Actions with tests, secret scanning (Gitleaks), Trivy scan and auto-publish to GHCR
> 🏗️ Terraform: modular VPC, subnets, NAT, security groups, ALB and an encrypted S3 bucket, with remote state locking
>
> Code and README: <your GitHub link>
>
> #DevOps #Docker #Terraform #GitHubActions #CloudComputing #Datheon
