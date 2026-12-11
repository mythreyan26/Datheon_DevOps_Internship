variable "project" {
  description = "Short project name (lowercase letters, numbers, hyphens)"
  type        = string
  default     = "datheon"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.project))
    error_message = "project must be 3-20 characters: lowercase letters, numbers or hyphens."
  }
}

variable "environment" {
  description = "dev, staging or prod"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid CIDR block, e.g. 10.0.0.0/16."
  }
}

variable "app_port" {
  type    = number
  default = 8000

  validation {
    condition     = var.app_port > 1023 && var.app_port < 65536
    error_message = "app_port must be between 1024 and 65535."
  }
}

variable "create_alb" {
  description = "Set false on LocalStack Community (ALB needs a paid LocalStack plan)"
  type        = bool
  default     = true
}

variable "use_localstack" {
  description = "Point Terraform at LocalStack (http://localhost:4566) instead of real AWS"
  type        = bool
  default     = false
}
