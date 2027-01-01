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
  description = "Resource-specific name. Keep it stable so the endpoint stays the same across re-creations."
  type        = string
}

variable "engine_family" {
  description = "POSTGRESQL, MYSQL or SQLSERVER."
  type        = string
  default     = "POSTGRESQL"
}

variable "role_arn" {
  description = "IAM role the proxy assumes to read db_secret_arn (created by the caller)."
  type        = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "security_group_ids" {
  type = list(string)
}

variable "db_instance_identifier" {
  type = string
}

variable "db_secret_arn" {
  description = "Secret with the database credentials (for example the RDS-managed master secret)."
  type        = string
}

variable "require_tls" {
  type    = bool
  default = true
}

variable "iam_auth" {
  description = "Require IAM authentication from clients."
  type        = bool
  default     = false
}

variable "idle_client_timeout" {
  description = "Seconds before an idle client connection is closed."
  type        = number
  default     = 1800
}

variable "max_connections_percent" {
  type    = number
  default = 90
}

variable "max_idle_connections_percent" {
  type    = number
  default = 50
}

variable "connection_borrow_timeout" {
  type    = number
  default = 120
}

variable "tags" {
  type    = map(string)
  default = {}
}
