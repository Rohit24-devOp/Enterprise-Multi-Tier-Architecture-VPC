output "vpc_id" {
  description = "The ID of the VPC."
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = aws_subnet.public[*].id
}

output "private_app_subnet_ids" {
  description = "IDs of the private application subnets."
  value       = aws_subnet.private_app[*].id
}

output "private_db_subnet_ids" {
  description = "IDs of the private database subnets."
  value       = aws_subnet.private_db[*].id
}

output "alb_dns_name" {
  description = "The DNS name of the Application Load Balancer."
  value       = aws_lb.alb.dns_name
}

output "bastion_public_ip" {
  description = "The public IP address of the Bastion Host."
  value       = aws_instance.bastion.public_ip
}

output "nat_gateway_ips" {
  description = "The public EIPs associated with the NAT Gateway(s)."
  value       = aws_eip.nat[*].public_ip
}
