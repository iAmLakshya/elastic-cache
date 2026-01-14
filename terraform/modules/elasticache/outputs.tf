output "endpoint" {
  value       = aws_elasticache_replication_group.this.primary_endpoint_address
  description = "Primary endpoint address of the replication group"
}

output "port" {
  value       = aws_elasticache_replication_group.this.port
  description = "Port number for the replication group"
}

output "replication_group_id" {
  value       = aws_elasticache_replication_group.this.replication_group_id
  description = "ID of the replication group"
}
