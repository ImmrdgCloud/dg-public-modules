output "instance_id" {
  description = "Use as --target for aws ssm start-session."
  value       = aws_instance.this.id
}

output "name" {
  description = "Name tag of the instance."
  value       = local.name
}

output "security_group_id" {
  value = aws_security_group.this.id
}

output "role_name" {
  value = aws_iam_role.this.name
}
