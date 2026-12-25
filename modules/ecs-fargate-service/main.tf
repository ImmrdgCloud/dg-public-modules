locals {
  name = "${var.name_prefix}-${var.team_prefix}-${var.resource_name}"
}

module "task_security_group" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 5.0"

  name         = "${local.name}-${var.task_security_group_prefix}-sg"
  description  = var.task_security_group_description
  vpc_id       = var.vpc_id
  egress_rules = ["all-all"]
  ingress_with_source_security_group_id = concat(
    var.load_balancer == null ? [] : [{
      from_port                = var.load_balancer.container_port
      to_port                  = var.load_balancer.container_port
      protocol                 = "tcp"
      source_security_group_id = module.alb_security_group.security_group_id
      description              = var.load_balancer.task_ingress_description
    }],
    [for rule in var.task_ingress : {
      from_port                = rule.port
      to_port                  = rule.port
      protocol                 = "tcp"
      source_security_group_id = rule.source_security_group_id
      description              = rule.description
    }],
  )
  tags = var.tags
}

module "alb_security_group" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 5.0"
  create  = var.load_balancer != null

  name                = "${local.name}-alb-sg"
  description         = try(var.load_balancer.security_group_description, null)
  vpc_id              = var.vpc_id
  ingress_rules       = ["http-80-tcp", "https-443-tcp"]
  ingress_cidr_blocks = ["0.0.0.0/0"]
  egress_rules        = ["all-all"]
  tags                = var.tags
}

module "alb" {
  source  = "terraform-aws-modules/alb/aws"
  version = "~> 9.0"
  create  = var.load_balancer != null

  name               = try(var.load_balancer.name, null)
  load_balancer_type = "application"
  vpc_id             = var.vpc_id
  subnets            = var.public_subnet_ids
  security_groups    = [module.alb_security_group.security_group_id]
  target_groups = {
    service = {
      name_prefix       = substr(try(var.load_balancer.target_group_name, "service"), 0, 6)
      protocol          = "HTTP"
      port              = try(var.load_balancer.container_port, 80)
      target_type       = "ip"
      create_attachment = false
      health_check = {
        path = try(var.load_balancer.health_check_path, "/")
      }
    }
  }
  listeners = {
    http = {
      port     = 80
      protocol = "HTTP"
      forward  = { target_group_key = "service" }
    }
  }
  tags = var.tags
}

module "cluster" {
  source  = "terraform-aws-modules/ecs/aws//modules/cluster"
  version = "~> 5.0"

  cluster_name = local.name
  cluster_settings = [{
    name  = "containerInsights"
    value = "disabled"
  }]
  tags = var.tags
}

module "service" {
  source  = "terraform-aws-modules/ecs/aws//modules/service"
  version = "~> 5.0"

  name          = "${local.name}${var.service_name_suffix}"
  cluster_arn   = module.cluster.arn
  cpu           = var.cpu
  memory        = var.memory
  desired_count = var.desired_count

  container_definitions = {
    main = {
      create                                 = true
      name                                   = var.container_definition.name
      image                                  = var.container_definition.image
      essential                              = var.container_definition.essential
      command                                = var.container_definition.command
      entrypoint                             = var.container_definition.entrypoint
      cpu                                    = var.container_definition.cpu
      memory                                 = var.container_definition.memory
      memory_reservation                     = var.container_definition.memory_reservation
      readonly_root_filesystem               = var.container_definition.readonly_root_filesystem
      working_directory                      = var.container_definition.working_directory
      user                                   = var.container_definition.user
      port_mappings                          = var.container_definition.port_mappings
      environment                            = var.container_definition.environment
      secrets                                = var.container_definition.secrets
      log_configuration                      = var.container_definition.log_configuration
      health_check                           = var.container_definition.health_check
      linux_parameters                       = var.container_definition.linux_parameters
      mount_points                           = var.container_definition.mount_points
      volumes_from                           = var.container_definition.volumes_from
      depends_on                             = var.container_definition.depends_on
      docker_labels                          = var.container_definition.docker_labels
      system_controls                        = var.container_definition.system_controls
      ulimits                                = var.container_definition.ulimits
      repository_credentials                 = var.container_definition.repository_credentials
      firelens_configuration                 = var.container_definition.firelens_configuration
      cloudwatch_log_group_retention_in_days = var.log_retention_days
      cloudwatch_log_group_tags              = var.tags
    }
  }
  assign_public_ip          = true
  enable_execute_command    = var.enable_execute_command
  subnet_ids                = var.public_subnet_ids
  security_group_ids        = [module.task_security_group.security_group_id]
  create_security_group     = false
  create_task_exec_iam_role = false
  task_exec_iam_role_arn    = var.task_execution_role_arn
  create_tasks_iam_role     = false
  tasks_iam_role_arn        = var.task_role_arn
  service_registries = var.service_discovery == null ? {} : {
    registry_arn = aws_service_discovery_service.this[0].arn
  }
  load_balancer = var.load_balancer == null ? {} : {
    service = {
      target_group_arn = module.alb.target_groups["service"].arn
      container_name   = var.load_balancer.container_name
      container_port   = var.load_balancer.container_port
    }
  }
  tags = var.tags
}

# ── Service discovery ─────────────────────────────────────────────────────────

resource "aws_service_discovery_service" "this" {
  count = var.service_discovery == null ? 0 : 1

  name = var.service_discovery.name

  dns_config {
    namespace_id   = var.service_discovery.namespace_id
    routing_policy = "MULTIVALUE"

    dns_records {
      type = "A"
      ttl  = var.service_discovery.dns_ttl
    }
  }

  tags = var.tags

  # ECS registers/deregisters task IPs itself. AWS does not return
  # health_check_custom_config, and any diff on it forces replacement, which
  # fails while instances are registered.
  lifecycle {
    ignore_changes = [health_check_custom_config]
  }
}
