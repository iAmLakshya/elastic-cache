output "security_group_id" {
  value       = aws_security_group.this.id
  description = "ID of the security group"
}

output "vpc_id" {
  value       = data.aws_vpc.default.id
  description = "ID of the default VPC"
}
