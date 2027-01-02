# A set of ECR repositories sharing one naming scheme and policy: immutable
# tags, scan on push, encryption, and a lifecycle rule that keeps the newest
# images. Creates no IAM; grant push/pull with the caller's roles or pass a
# repository policy.

locals {
  # <name_prefix>-<team_prefix>[-<environment>]-<resource_name>
  names = {
    for r in var.resource_names :
    r => join("-", compact([var.name_prefix, var.team_prefix, var.environment, r]))
  }
}

resource "aws_ecr_repository" "this" {
  for_each = local.names

  name                 = each.value
  image_tag_mutability = var.image_tag_mutability
  force_delete         = var.force_delete

  image_scanning_configuration {
    scan_on_push = var.scan_on_push
  }

  encryption_configuration {
    encryption_type = var.kms_key_arn == null ? "AES256" : "KMS"
    kms_key         = var.kms_key_arn
  }

  tags = merge(var.tags, { Name = each.value })
}

resource "aws_ecr_lifecycle_policy" "this" {
  for_each = aws_ecr_repository.this

  repository = each.value.name
  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Expire untagged images after ${var.untagged_expiry_days} days"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = var.untagged_expiry_days
        }
        action = { type = "expire" }
      },
      {
        rulePriority = 2
        description  = "Keep the newest ${var.keep_image_count} images"
        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = var.keep_image_count
        }
        action = { type = "expire" }
      },
    ]
  })
}

resource "aws_ecr_repository_policy" "this" {
  for_each = var.repository_policy_json == null ? {} : aws_ecr_repository.this

  repository = each.value.name
  policy     = var.repository_policy_json
}
