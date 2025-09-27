variable "aws_region"  { type = string }
variable "aws_profile" { type = string }

variable "vpc_name" { type = string }
variable "vpc_cidr" { type = string }

variable "public_subnets" {
  description = "Map of public subnets with keys like public-1/public-2"
  type = map(object({
    cidr = string
    az   = string
  }))
}

variable "private_subnets" {
  description = "Map of private subnets with keys like private-1/private-2"
  type = map(object({
    cidr = string
    az   = string
  }))
}

variable "enable_multi_az_nat" {
  type        = bool
  default     = false
  description = "true = one NAT per AZ; false = single NAT in nat_gateway_public_subnet_key"
}

variable "nat_gateway_public_subnet_key" {
  type        = string
  default     = "public-1"
  description = "Used when enable_multi_az_nat=false"
}

variable "extra_tags" {
  type    = map(string)
  default = {}
}