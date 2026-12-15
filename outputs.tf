output "vpc_id" {
  description = "ID of the created VPC."
  value       = aws_vpc.main.id
}

output "subnet_ids" {
  description = "Subnet IDs keyed by name."
  value       = { for name, subnet in aws_subnet.main : name => subnet.id }
}

output "route_table_ids" {
  description = "Route table IDs keyed by tier."
  value       = { for tier, route_table in aws_route_table.tier : tier => route_table.id }
}

output "peering_connection_id" {
  description = "Peering connection to the default VPC."
  value       = aws_vpc_peering_connection.default.id
}
