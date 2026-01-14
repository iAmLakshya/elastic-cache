output "bucket_name" {
  value       = aws_s3_bucket.terraform_state.id
  description = "Name of the S3 bucket for Terraform state"
}

output "bucket_arn" {
  value       = aws_s3_bucket.terraform_state.arn
  description = "ARN of the S3 bucket for Terraform state"
}

output "bucket_region" {
  value       = aws_s3_bucket.terraform_state.region
  description = "Region of the S3 bucket for backend configuration"
}
