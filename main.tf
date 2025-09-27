provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile

  default_tags {
    tags = merge(
      {
        Project     = var.vpc_name
        Provisioner = "terraform"
      },
      var.extra_tags
    )
  }
}

module "network" {
  source = "./modules/network"

  vpc_name                      = var.vpc_name
  vpc_cidr                      = var.vpc_cidr
  public_subnets                = var.public_subnets
  private_subnets               = var.private_subnets
  enable_multi_az_nat           = var.enable_multi_az_nat
  nat_gateway_public_subnet_key = var.nat_gateway_public_subnet_key
}