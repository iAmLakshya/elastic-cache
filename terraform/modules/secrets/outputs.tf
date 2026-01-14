output "secret_arn" {
  value       = aws_secretsmanager_secret.this.arn
  description = "ARN of the created secret"
}

output "secret_id" {
  value       = aws_secretsmanager_secret.this.id
  description = "ID of the secret"
}

output "password" {
  value       = random_password.this.result
  sensitive   = true
  description = "The generated password"
}
