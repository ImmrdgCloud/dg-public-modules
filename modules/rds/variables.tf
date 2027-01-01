variable "name_prefix" {
  description = "Account-family or organization prefix, e.g. dg-pc."
  type        = string
}

variable "team_prefix" {
  description = "Owning team, e.g. t1-data."
  type        = string
}

variable "environment" {
  description = "Optional environment, e.g. dev. When set, names are <name_prefix>-<team_prefix>-<environment>-<resource_name>."
  type        = string
  default     = ""
}

variable "resource_name" {
  description = "Resource-specific name, e.g. plane-db."
  type        = string
}

variable "subnet_ids" {
  description = "Private subnets for the DB subnet group (at least two AZs)."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "At least two subnets (in different AZs) are required."
  }
}

variable "security_group_ids" {
  description = "Security groups for the instance (created by the caller)."
  type        = list(string)
}

variable "engine" {
  description = "RDS engine, e.g. postgres, mysql, mariadb."
  type        = string
  default     = "postgres"
}

variable "engine_version" {
  description = "Engine version, e.g. 16 (major only lets RDS pick the latest minor)."
  type        = string
}

variable "instance_class" {
  type    = string
  default = "db.t4g.micro"
}

variable "port" {
  description = "Listener port. null uses the engine default."
  type        = number
  default     = null
}

variable "db_name" {
  description = "Initial database name (null creates none)."
  type        = string
  default     = null
}

variable "master_username" {
  type = string
}

variable "master_user_secret_kms_key_id" {
  description = "KMS key for the managed master secret. null uses the AWS-managed key."
  type        = string
  default     = null
}

variable "allocated_storage" {
  type    = number
  default = 20
}

variable "max_allocated_storage" {
  description = "Storage autoscaling ceiling in GB (0 disables autoscaling)."
  type        = number
  default     = 0
}

variable "storage_type" {
  type    = string
  default = "gp3"
}

variable "kms_key_id" {
  description = "KMS key for storage encryption. null uses the AWS-managed key."
  type        = string
  default     = null
}

variable "multi_az" {
  type    = bool
  default = false
}

variable "parameter_group_family" {
  description = "Create a parameter group in this family (e.g. postgres16). null uses the engine default group."
  type        = string
  default     = null
}

variable "parameters" {
  description = "Parameters for the created parameter group."
  type = list(object({
    name         = string
    value        = string
    apply_method = optional(string, "pending-reboot")
  }))
  default = []
}

variable "iam_database_authentication_enabled" {
  type    = bool
  default = false
}

variable "backup_retention_days" {
  type    = number
  default = 7
}

variable "backup_window" {
  type    = string
  default = null
}

variable "maintenance_window" {
  type    = string
  default = null
}

variable "auto_minor_version_upgrade" {
  type    = bool
  default = true
}

variable "apply_immediately" {
  type    = bool
  default = false
}

variable "performance_insights_enabled" {
  type    = bool
  default = false
}

variable "cloudwatch_logs_exports" {
  description = "Log types to export, e.g. [\"postgresql\"]."
  type        = list(string)
  default     = []
}

variable "deletion_protection" {
  type    = bool
  default = true
}

variable "skip_final_snapshot" {
  description = "false takes a final snapshot named <name>-final on delete."
  type        = bool
  default     = false
}

variable "tags" {
  type    = map(string)
  default = {}
}
