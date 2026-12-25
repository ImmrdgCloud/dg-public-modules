variable "name_prefix" { type = string }
variable "team_prefix" { type = string }
variable "resource_name" { type = string }
variable "service_name_suffix" {
  type    = string
  default = ""
}
variable "vpc_id" { type = string }
variable "public_subnet_ids" { type = list(string) }
variable "cpu" { type = number }
variable "memory" { type = number }
variable "desired_count" { type = number }
variable "container_definition" {
  description = "Single ECS container definition. The wrapper supplies the stable upstream key and creation flag."
  type = object({
    name                     = string
    image                    = string
    essential                = optional(bool, true)
    command                  = optional(list(string), [])
    entrypoint               = optional(list(string), [])
    cpu                      = optional(number)
    memory                   = optional(number)
    memory_reservation       = optional(number)
    readonly_root_filesystem = optional(bool)
    working_directory        = optional(string)
    user                     = optional(string)
    port_mappings            = optional(list(any), [])
    environment              = optional(list(object({ name = string, value = string })), [])
    secrets                  = optional(list(object({ name = string, valueFrom = string })), [])
    log_configuration        = optional(any, {})
    health_check             = optional(any, {})
    linux_parameters         = optional(any, {})
    mount_points             = optional(list(any), [])
    volumes_from             = optional(list(any), [])
    depends_on               = optional(list(any), [])
    docker_labels            = optional(map(string), {})
    system_controls          = optional(list(any), [])
    ulimits                  = optional(list(any), [])
    repository_credentials   = optional(any, {})
    firelens_configuration   = optional(any, {})
  })
}
variable "log_group_name" { type = string }
variable "log_retention_days" { type = number }
variable "task_execution_role_arn" {
  description = "ARN of the pre-created ECS task execution IAM role."
  type        = string
}
variable "task_role_arn" {
  description = "ARN of the pre-created ECS task IAM role."
  type        = string
}
variable "task_security_group_description" { type = string }
variable "task_security_group_prefix" { type = string }
variable "task_egress_description" {
  type    = string
  default = null
}
variable "tags" { type = map(string) }
variable "load_balancer" {
  type = object({
    name                       = string
    target_group_name          = string
    container_name             = string
    container_port             = number
    health_check_path          = string
    security_group_description = string
    task_ingress_description   = string
  })
  default = null
}

variable "service_discovery" {
  description = <<-EOT
    Register the service in a Cloud Map private DNS namespace as
    `<name>.<namespace>` (A records with the task IPs). null disables it.
  EOT
  type = object({
    namespace_id = string
    name         = string
    dns_ttl      = optional(number, 10)
  })
  default = null
}

variable "task_ingress" {
  description = "Extra ingress rules on the task security group (port from a source security group)."
  type = list(object({
    port                     = number
    source_security_group_id = string
    description              = string
  }))
  default = []
}

variable "enable_execute_command" {
  description = "Enable ECS Exec (SSM) on the tasks, e.g. for port forwarding. The task role needs ssmmessages permissions."
  type        = bool
  default     = false
}
