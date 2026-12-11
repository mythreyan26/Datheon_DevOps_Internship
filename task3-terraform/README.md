# Task 3 - Terraform 🏗️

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
task3-terraform/
├── modules/vpc        network, subnets, gateways, route tables
├── modules/security   firewall rules (least privilege)
├── modules/storage    encrypted, private S3 bucket
├── modules/alb        load balancer
├── bootstrap/         creates the S3 bucket + DynamoDB table for remote state
└── main.tf ...        puts the modules together
```

**Try it for free with LocalStack** (a fake AWS on your laptop, run from inside `task3-terraform/`):
```bash
docker run -d --name localstack -p 4566:4566 -e LOCALSTACK_AUTH_TOKEN localstack/localstack

cd bootstrap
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

**Security check:** `tfsec .` (from inside `task3-terraform/`)
