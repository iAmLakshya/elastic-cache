variable "secret_name" {
  type        = string
  description = "Name for the secret in Secrets Manager"
}

variable "password_length" {
  type        = number
  default     = 32
  description = "Length of the generated password"
}
