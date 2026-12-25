# Cloud Map private DNS namespace. AWS creates (and owns) a private Route53
# hosted zone with the same name, associated with the VPC. ECS services
# register into it and their task IPs are kept up to date automatically.

resource "aws_service_discovery_private_dns_namespace" "this" {
  name        = var.namespace_name
  description = "${var.name_prefix}-${var.team_prefix}-${var.resource_name}"
  vpc         = var.vpc_id
  tags        = var.tags
}
