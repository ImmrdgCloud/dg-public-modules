locals {
  name = "${var.name_prefix}-${var.team_prefix}-${var.resource_name}"
}

# ──────────────────────────────────────────────────────────────
# Scale UP  – weekday mornings (default Mon–Fri 08:00)
# Uses EventBridge Scheduler universal target to call ECS
# UpdateService directly — no Lambda required.
# ──────────────────────────────────────────────────────────────
resource "aws_scheduler_schedule" "scale_up" {
  name                         = "${local.name}-scale-up"
  schedule_expression          = var.scale_up_schedule
  schedule_expression_timezone = var.timezone
  state                        = var.enabled ? "ENABLED" : "DISABLED"

  flexible_time_window { mode = "OFF" }

  target {
    arn      = "arn:aws:scheduler:::aws-sdk:ecs:updateService"
    role_arn = var.scheduler_role_arn

    input = jsonencode({
      Cluster      = var.cluster_name
      Service      = var.service_name
      DesiredCount = var.scale_up_desired_count
    })
  }
}

# ──────────────────────────────────────────────────────────────
# Scale DOWN – weekday evenings (default Mon–Fri 20:00)
# Sets desired count to 0 so no Fargate tasks run overnight
# or on weekends.  GitHub retries webhook delivery for up to
# 3 days, so Atlantis will catch up when it scales back up.
# ──────────────────────────────────────────────────────────────
resource "aws_scheduler_schedule" "scale_down" {
  name                         = "${local.name}-scale-down"
  schedule_expression          = var.scale_down_schedule
  schedule_expression_timezone = var.timezone
  state                        = var.enabled ? "ENABLED" : "DISABLED"

  flexible_time_window { mode = "OFF" }

  target {
    arn      = "arn:aws:scheduler:::aws-sdk:ecs:updateService"
    role_arn = var.scheduler_role_arn

    input = jsonencode({
      Cluster      = var.cluster_name
      Service      = var.service_name
      DesiredCount = 0
    })
  }
}
