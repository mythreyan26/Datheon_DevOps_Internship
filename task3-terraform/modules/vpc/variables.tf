variable "name" {
  description = "Prefix used in resource names"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "azs" {
  description = "Exactly two Availability Zones"
  type        = list(string)

  validation {
    condition     = length(var.azs) == 2
    error_message = "Please give exactly 2 Availability Zones."
  }
}

variable "public_subnet_cidrs" {
  description = "CIDRs for the 2 public subnets"
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "CIDRs for the 2 private subnets"
  type        = list(string)
}
