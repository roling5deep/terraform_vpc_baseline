aws_region  = "us-west-1"
aws_profile = "edge"

vpc_name = "ryan-dev-9272925"
vpc_cidr = "10.0.0.0/16"

public_subnets = {
  public-1 = { cidr = "10.0.1.0/24", az = "us-west-1a" }
  public-2 = { cidr = "10.0.2.0/24", az = "us-west-1b" }
}

private_subnets = {
  private-1 = { cidr = "10.0.10.0/24", az = "us-west-1a" }
  private-2 = { cidr = "10.0.20.0/24", az = "us-west-1b" }
}

enable_multi_az_nat           = true
nat_gateway_public_subnet_key = "public-1"

extra_tags = {
  Owner = "ryan"
  Env   = "dev"
}