# Using Google Antigravity to run and polish this project

Antigravity is an AI-powered, agent-based IDE. Use it as your "pair programmer" to
run, check and explain everything. (Menu names can change between versions. If
something looks different, just ask the agent in the chat panel.)

## 1. Open the project
1. Install Docker Desktop, Git, Python 3.12 and Terraform first.
2. In Antigravity: **File → Open Folder** → choose `Datheon_DevOps_Internship`.

## 2. Prompts to paste into the agent (one at a time)

**Understand the code (great for your video):**
> Explain this project to a beginner. Walk through task1-docker/app/Dockerfile line by line and tell me why each line exists.

**Task 1 - Docker:**
> Inside task1-docker/, copy .env.example to .env with a strong password. Run docker compose -f docker-compose.prod.yml up -d, wait until all three services are healthy, then call /visit three times and show me the output.

> From task1-docker/, run scripts/compare-size.sh and scripts/scan.sh. Tell me the exact image sizes, the percentage saved, and whether Trivy found anything HIGH or CRITICAL. If it did, fix it.

**Task 2 - CI/CD:**
> Create a Git repo, commit everything with sensible messages, and help me push it to a new GitHub repo named Datheon_DevOps_Internship. Never commit the .env file.

> Open the Actions tab result (or read the logs I paste) and explain any failing step in simple words, then fix it.

**Task 3 - Terraform:**
> Start LocalStack in Docker. From task3-terraform/, run bootstrap/ first, then terraform init, validate and plan using localstack.tfvars. Explain the plan in simple words, then apply, and finally destroy.

**Polish:**
> Review my README for a beginner reader. Check that every command works exactly as written.

## 3. Tips
- Let the agent run commands, but **read what it does** before approving. You must be able to explain every file in your video.
- Use the built-in browser to open `http://localhost:8000/visit`.
- Screenshot the healthy containers, the size comparison, the green pipeline and the terraform plan. Put them in a `docs/screenshots/` folder and mention them in the README.
