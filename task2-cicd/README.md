# Task 2 - CI/CD with GitHub Actions ⚙️

Workflow file: [`.github/workflows/ci-cd.yml`](../.github/workflows/ci-cd.yml)

Every pull request and every push to `main` runs this pipeline:

```
 test (Python 3.11 + 3.12, in parallel) ─┐
 security-scan (Gitleaks + Bandit)      ─┼─►  build image ─► Trivy scan ─► push to GHCR ─► Discord message
 terraform-validate                     ─┘
```

- **test**: `flake8` (code style) and `pytest` (unit tests) in [`task1-docker/app`](../task1-docker/app).
- **security-scan**: Gitleaks finds leaked passwords/keys, Bandit finds risky Python code.
- **terraform-validate**: checks formatting and validates [`task3-terraform/`](../task3-terraform).
- **build-and-push**: builds the image from [`task1-docker/app`](../task1-docker/app), scans it with Trivy (`HIGH,CRITICAL`), then pushes it to GitHub Container Registry (`ghcr.io`). Each image is tagged with the **git commit SHA** and `latest`. Pull requests build and scan but never push.
- **notify**: sends pass/fail to Discord.

## Setup (one time)
1. Push this repo to GitHub, named `Datheon_DevOps_Internship`.
2. *(Optional)* Add a repository secret `DISCORD_WEBHOOK_URL` (Settings → Secrets and variables → Actions). Without it the notify step just skips.
3. Push to `main` and watch the **Actions** tab.
