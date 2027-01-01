# RDS Proxy in front of one DB instance. The IAM role and security groups are
# passed in; the module creates neither. Keep it in its own state when it is
# created and destroyed more often than the database.

locals {
  # <name_prefix>-<team_prefix>[-<environment>]-<resource_name>
  name = join("-", compact([var.name_prefix, var.team_prefix, var.environment, var.resource_name]))
}

resource "aws_db_proxy" "this" {
  name                   = local.name
  engine_family          = var.engine_family
  role_arn               = var.role_arn
  vpc_subnet_ids         = var.subnet_ids
  vpc_security_group_ids = var.security_group_ids
  require_tls            = var.require_tls
  idle_client_timeout    = var.idle_client_timeout
  debug_logging          = false

  auth {
    auth_scheme = "SECRETS"
    iam_auth    = var.iam_auth ? "REQUIRED" : "DISABLED"
    secret_arn  = var.db_secret_arn
  }

  tags = var.tags
}

resource "aws_db_proxy_default_target_group" "this" {
  db_proxy_name = aws_db_proxy.this.name

  connection_pool_config {
    max_connections_percent      = var.max_connections_percent
    max_idle_connections_percent = var.max_idle_connections_percent
    connection_borrow_timeout    = var.connection_borrow_timeout
  }
}

resource "aws_db_proxy_target" "this" {
  db_proxy_name          = aws_db_proxy.this.name
  target_group_name      = aws_db_proxy_default_target_group.this.name
  db_instance_identifier = var.db_instance_identifier
}
