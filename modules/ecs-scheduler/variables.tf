variable "name_prefix" { type = string }
variable "team_prefix" { type = string }
variable "resource_name" {
  description = "Short label for the scheduled service (e.g. atlantis, gh-runners)."
  type        = string
}

variable "cluster_name" {
  description = "Name of the ECS cluster."
  type        = string
}

variable "service_name" {
  description = "Name of the ECS service."
  type        = string
}

variable "scheduler_role_arn" {
  description = "ARN of the IAM role EventBridge Scheduler assumes to call ecs:UpdateService."
  type        = string
}

variable "enabled" {
  description = "Enable or disable the schedules."
  type        = bool
  default     = true
}

variable "scale_up_schedule" {
  description = "Cron expression for scale-up. Default: weekdays at 08:00."
  type        = string
  default     = "cron(0 8 ? * MON-FRI *)"
}

variable "scale_down_schedule" {
  description = "Cron expression for scale-down. Default: weekdays at 20:00."
  type        = string
  default     = "cron(0 20 ? * MON-FRI *)"
}

variable "scale_up_desired_count" {
  description = "Desired task count during active hours."
  type        = number
  default     = 1
}

variable "timezone" {
  description = "IANA timezone for schedule evaluation."
  type        = string
  default     = "America/New_York"
}
