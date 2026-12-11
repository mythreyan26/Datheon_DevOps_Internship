# Remote state in S3 with DynamoDB locking.
# The bucket/table names are NOT written here; pass them at init time:
#   terraform init -backend-config=backend.hcl
# (see backend.hcl.example and terraform/bootstrap)
terraform {
  backend "s3" {}
}
