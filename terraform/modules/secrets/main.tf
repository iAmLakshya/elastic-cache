resource "random_password" "this" {
  length           = var.password_length
  special          = true
  override_special = "!&#$^<>-"
}

resource "aws_secretsmanager_secret" "this" {
  name = var.secret_name
}

resource "aws_secretsmanager_secret_version" "this" {
  secret_id     = aws_secretsmanager_secret.this.id
  secret_string = random_password.this.result
}
