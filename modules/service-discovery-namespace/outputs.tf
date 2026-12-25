output "namespace_id" {
  value = aws_service_discovery_private_dns_namespace.this.id
}

output "namespace_arn" {
  value = aws_service_discovery_private_dns_namespace.this.arn
}

output "namespace_name" {
  value = aws_service_discovery_private_dns_namespace.this.name
}

output "hosted_zone_id" {
  description = "Private Route53 hosted zone created for the namespace."
  value       = aws_service_discovery_private_dns_namespace.this.hosted_zone
}
