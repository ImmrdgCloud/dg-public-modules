output "repository_names" {
  description = "Repository name by resource name."
  value       = { for k, r in aws_ecr_repository.this : k => r.name }
}

output "repository_urls" {
  description = "Repository URL by resource name."
  value       = { for k, r in aws_ecr_repository.this : k => r.repository_url }
}

output "repository_arns" {
  description = "Repository ARN by resource name."
  value       = { for k, r in aws_ecr_repository.this : k => r.arn }
}
