output "redis_security_group_id" {
  value       = module.security_group.security_group_id
  description = "ID of the Redis security group"
}

output "vpc_id" {
  value       = module.security_group.vpc_id
  description = "ID of the default VPC"
}

output "redis_auth_secret_arn" {
  value       = module.secrets.secret_arn
  description = "ARN of the Redis AUTH token secret"
}

output "redis_endpoint" {
  value       = module.elasticache.endpoint
  description = "Primary endpoint of the Redis cluster"
}

output "redis_port" {
  value       = module.elasticache.port
  description = "Port of the Redis cluster"
}
