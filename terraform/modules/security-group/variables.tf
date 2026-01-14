variable "name" {
  type        = string
  description = "Security group name"
}

variable "allowed_cidr_blocks" {
  type        = list(string)
  default     = null
  description = "CIDRs allowed to access Redis. Defaults to VPC CIDR if not specified."
}
