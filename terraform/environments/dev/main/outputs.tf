output "redis_security_group_id" {
  value       = module.security_group.security_group_id
  description = "ID of the Redis security group"
}

output "vpc_id" {
  value       = module.security_group.vpc_id
  description = "ID of the default VPC"
}
