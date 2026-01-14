variable "replication_group_id" {
  type        = string
  description = "ID of the replication group"
}

variable "description" {
  type        = string
  default     = "Redis cluster"
  description = "Description for the replication group"
}

variable "node_type" {
  type        = string
  default     = "cache.t3.micro"
  description = "Instance type for cache nodes"
}

variable "num_cache_clusters" {
  type        = number
  default     = 1
  description = "Number of cache clusters in the replication group"
}

variable "engine_version" {
  type        = string
  default     = "7.1"
  description = "Redis engine version"
}

variable "security_group_ids" {
  type        = list(string)
  description = "List of security group IDs for the cache cluster"
}

variable "subnet_ids" {
  type        = list(string)
  description = "List of subnet IDs for the cache subnet group"
}

variable "auth_token" {
  type        = string
  sensitive   = true
  description = "AUTH token for Redis authentication"
}
