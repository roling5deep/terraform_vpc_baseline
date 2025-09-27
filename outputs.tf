# VPC and IGW
output "vpc_id" { value = module.network.vpc_id }
output "igw_id" { value = module.network.igw_id }

# Subnets
output "public_subnet_ids"  { value = module.network.public_subnet_ids }
output "private_subnet_ids" { value = module.network.private_subnet_ids }

# Route tables
output "public_route_table_id"   { value = module.network.public_route_table_id }
output "private_route_table_ids" { value = module.network.private_route_table_ids }

# NAT
output "nat_gateway_ids" { value = module.network.nat_gateway_ids }
output "nat_eip_ids"     { value = module.network.nat_eip_ids }