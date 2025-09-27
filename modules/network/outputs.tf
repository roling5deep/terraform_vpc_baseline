output "vpc_id"  { value = aws_vpc.this.id }
output "igw_id"  { value = aws_internet_gateway.this.id }

output "public_subnet_ids"  { value = { for k, s in aws_subnet.public  : k => s.id } }
output "private_subnet_ids" { value = { for k, s in aws_subnet.private : k => s.id } }

output "public_route_table_id"   { value = aws_route_table.public.id }
output "private_route_table_ids" { value = { for k, r in aws_route_table.private : k => r.id } }

output "nat_gateway_ids" { value = { for k, n in aws_nat_gateway.this : k => n.id } }
output "nat_eip_ids"     { value = { for k, e in aws_eip.nat           : k => e.id } }