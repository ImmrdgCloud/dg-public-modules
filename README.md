# DG Public Terraform Modules

Provider-agnostic Terraform module packages for AWS infrastructure. Every module:

- has no provider configuration;
- declares its provider requirements and Terraform version;
- accepts names, tags, and infrastructure identifiers from the consumer; and
- is versioned from this repository's `main` branch.

Each module requires `name_prefix`, `team_prefix`, and a resource-specific
name input. It composes resource names as
`${name_prefix}-${team_prefix}-${resource_name}`.

Modules that take an optional `environment` insert it after the team:
`${name_prefix}-${team_prefix}-${environment}-${resource_name}` (for example
`dg-pc-t1-data-dev-plane-db`).

Available modules:

- `vpc`: VPC, subnet tiers, route tables, and an S3 gateway endpoint
- `ecs-fargate-service`: Fargate service with optional public ALB or Cloud Map service discovery, logs, SSM secrets, and security groups (IAM roles are passed in)
- `service-discovery-namespace`: Cloud Map private DNS namespace (private Route53 zone) for a VPC
- `api-gateway`: HTTP API, one configurable integration, route, and stage
- `rds`: RDS DB instance (any engine, PostgreSQL by default) with its subnet group and optional parameter group; encrypted, private, RDS-managed master password, deletion protection, final snapshot
- `rds-proxy`: RDS Proxy (secrets auth, TLS) with its default target group and one DB instance target; role and security groups are passed in
- `ecr-repositories`: a set of ECR repositories with one naming scheme: immutable tags, scan on push, encryption, lifecycle (untagged expiry, keep newest N), optional repository policy; no IAM
- `ssm-bastion`: SSM-only EC2 port-forwarding host (no SSH, no inbound) with its security group; the instance profile is passed in; opens egress/ingress to the target security groups you pass
- `github-oidc-ecr-role`: GitHub Actions OIDC role for publishing to a caller-selected ECR repository
- `github-oidc-role`: generic GitHub Actions OIDC role (caller-supplied provider, subjects, policies and permissions boundary)
- `github-repository`: GitHub repository with settings, optional Actions access level and branch protection (uses the `integrations/github` provider; `name` is used as-is, without prefixes)
