data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_caller_identity" "current" {}

locals {
  name = "${var.project}-${var.environment}"
  azs  = slice(data.aws_availability_zones.available.names, 0, 2)

  # Carve the VPC range into small pieces automatically
  public_subnet_cidrs  = [for i in range(2) : cidrsubnet(var.vpc_cidr, 8, i)]
  private_subnet_cidrs = [for i in range(2) : cidrsubnet(var.vpc_cidr, 8, i + 10)]
}

module "vpc" {
  source               = "./modules/vpc"
  name                 = local.name
  vpc_cidr             = var.vpc_cidr
  azs                  = local.azs
  public_subnet_cidrs  = local.public_subnet_cidrs
  private_subnet_cidrs = local.private_subnet_cidrs
}

module "security" {
  source   = "./modules/security"
  name     = local.name
  vpc_id   = module.vpc.vpc_id
  app_port = var.app_port
}

module "storage" {
  source      = "./modules/storage"
  bucket_name = "${local.name}-artifacts-${data.aws_caller_identity.current.account_id}"
}

module "alb" {
  count             = var.create_alb ? 1 : 0
  source            = "./modules/alb"
  name              = local.name
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  security_group_id = module.security.alb_sg_id
  app_port          = var.app_port
}
