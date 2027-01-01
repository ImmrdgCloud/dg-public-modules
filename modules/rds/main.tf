# RDS DB instance with its subnet group (and optionally a parameter group).
# Network (subnets, security groups) is passed in; the module creates none.
# Safe defaults: encrypted, private, RDS-managed master password in Secrets
# Manager, deletion protection, final snapshot on delete.

locals {
  # <name_prefix>-<team_prefix>[-<environment>]-<resource_name>
  name = join("-", compact([var.name_prefix, var.team_prefix, var.environment, var.resource_name]))

  default_ports = {
    postgres        = 5432
    mysql           = 3306
    mariadb         = 3306
    "sqlserver-ex"  = 1433
    "sqlserver-web" = 1433
    "sqlserver-se"  = 1433
    "sqlserver-ee"  = 1433
  }
  port = coalesce(var.port, lookup(local.default_ports, var.engine, null))

  create_parameter_group = var.parameter_group_family != null
}

resource "aws_db_subnet_group" "this" {
  name        = local.name
  description = "Subnets for ${local.name}"
  subnet_ids  = var.subnet_ids
  tags        = var.tags
}

resource "aws_db_parameter_group" "this" {
  count = local.create_parameter_group ? 1 : 0

  name        = local.name
  family      = var.parameter_group_family
  description = "Parameters for ${local.name}"

  dynamic "parameter" {
    for_each = var.parameters
    content {
      name         = parameter.value.name
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }

  tags = var.tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_db_instance" "this" {
  identifier     = local.name
  engine         = var.engine
  engine_version = var.engine_version
  instance_class = var.instance_class

  db_name  = var.db_name
  username = var.master_username
  # RDS generates the password and keeps it in Secrets Manager (rds!db-...).
  manage_master_user_password   = true
  master_user_secret_kms_key_id = var.master_user_secret_kms_key_id

  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = var.storage_type
  storage_encrypted     = true
  kms_key_id            = var.kms_key_id

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = var.security_group_ids
  parameter_group_name   = local.create_parameter_group ? aws_db_parameter_group.this[0].name : null
  publicly_accessible    = false
  multi_az               = var.multi_az
  port                   = local.port

  iam_database_authentication_enabled = var.iam_database_authentication_enabled

  backup_retention_period    = var.backup_retention_days
  backup_window              = var.backup_window
  maintenance_window         = var.maintenance_window
  copy_tags_to_snapshot      = true
  auto_minor_version_upgrade = var.auto_minor_version_upgrade
  apply_immediately          = var.apply_immediately

  performance_insights_enabled    = var.performance_insights_enabled
  enabled_cloudwatch_logs_exports = var.cloudwatch_logs_exports

  deletion_protection       = var.deletion_protection
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : "${local.name}-final"

  tags = var.tags
}
