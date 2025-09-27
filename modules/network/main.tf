# VPC
resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = "${var.vpc_name}-vpc" }
}

# Internet Gateway
resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = "${var.vpc_name}-igw" }
}

# Public subnets
resource "aws_subnet" "public" {
  for_each = var.public_subnets

  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = true

  tags = { Name = "${var.vpc_name}-subnet-${each.key}" }
}

# Public route table + default route to IGW
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id
  tags   = { Name = "${var.vpc_name}-rtb-public" }
}

resource "aws_route" "public_igw" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}

resource "aws_route_table_association" "public" {
  for_each       = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# NAT — single or per-AZ
locals {
  nat_public_subnets = var.enable_multi_az_nat ? var.public_subnets : tomap({
    (var.nat_gateway_public_subnet_key) = var.public_subnets[var.nat_gateway_public_subnet_key]
  })
}

resource "aws_eip" "nat" {
  for_each = local.nat_public_subnets
  domain   = "vpc"
  tags     = { Name = "${var.vpc_name}-nat-eip-${each.key}" }
}

resource "aws_nat_gateway" "this" {
  for_each      = aws_eip.nat
  allocation_id = each.value.id
  subnet_id     = aws_subnet.public[each.key].id
  depends_on    = [aws_internet_gateway.this]
  tags          = { Name = "${var.vpc_name}-natgw-${each.key}" }
}

# Private subnets
resource "aws_subnet" "private" {
  for_each = var.private_subnets

  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az

  tags = { Name = "${var.vpc_name}-subnet-${each.key}" }
}

# One private RTB per private subnet
resource "aws_route_table" "private" {
  for_each = var.private_subnets

  vpc_id = aws_vpc.this.id
  tags   = { Name = "${var.vpc_name}-rtb-${each.key}" }
}

# Map AZ -> public subnet key (for multi-AZ NAT)
locals {
  public_subnet_by_az = { for k, s in var.public_subnets : s.az => k }
  nat_gw_ids          = { for k, ngw in aws_nat_gateway.this : k => ngw.id }

  nat_id_for_private = {
    for pk, ps in var.private_subnets :
    pk => (
      var.enable_multi_az_nat
      ? lookup(local.nat_gw_ids, lookup(local.public_subnet_by_az, ps.az, var.nat_gateway_public_subnet_key))
      : aws_nat_gateway.this[var.nat_gateway_public_subnet_key].id
    )
  }
}

# Private default routes to NAT
resource "aws_route" "private_nat" {
  for_each               = var.private_subnets
  route_table_id         = aws_route_table.private[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = local.nat_id_for_private[each.key]
}

# Associate private subnets to their RTB (FIXED)
resource "aws_route_table_association" "private" {
  for_each       = var.private_subnets
  subnet_id      = aws_subnet.private[each.key].id
  route_table_id = aws_route_table.private[each.key].id
}