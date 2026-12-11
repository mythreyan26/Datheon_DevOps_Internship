variable "bucket_name" {
  description = "Globally unique S3 bucket name"
  type        = string
}

variable "force_destroy" {
  description = "Allow 'terraform destroy' to delete a non-empty bucket (fine for a lab)"
  type        = bool
  default     = true
}
