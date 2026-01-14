resource "aws_elasticache_subnet_group" "this" {
  name       = "${var.replication_group_id}-subnet"
  subnet_ids = var.subnet_ids
}

resource "aws_elasticache_replication_group" "this" {
  replication_group_id = var.replication_group_id
  description          = var.description

  node_type          = var.node_type
  num_cache_clusters = var.num_cache_clusters
  engine             = "redis"
  engine_version     = var.engine_version
  port               = 6379

  security_group_ids = var.security_group_ids
  subnet_group_name  = aws_elasticache_subnet_group.this.name

  transit_encryption_enabled = true
  at_rest_encryption_enabled = true
  auth_token                 = var.auth_token

  automatic_failover_enabled = var.num_cache_clusters > 1
  multi_az_enabled           = var.num_cache_clusters > 1
}
