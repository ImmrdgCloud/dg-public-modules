variable "name_prefix" { type = string }
variable "team_prefix" { type = string }
variable "resource_name" {
  description = "Short label for the role (e.g. platform-plan)."
  type        = string
}

variable "oidc_provider_arn" {
  description = "ARN of the existing token.actions.githubusercontent.com OIDC provider."
  type        = string
}

variable "subjects" {
  description = <<-EOT
    Allowed GitHub OIDC `sub` values (StringLike), e.g.
    "repo:Org/Repo:pull_request" or "repo:Org/Repo:environment:prod".
  EOT
  type        = list(string)

  validation {
    condition     = length(var.subjects) > 0 && alltrue([for s in var.subjects : startswith(s, "repo:")])
    error_message = "subjects must be non-empty and every entry must start with \"repo:\"."
  }
}

variable "managed_policy_arns" {
  description = "Managed policies to attach."
  type        = list(string)
  default     = []
}

variable "inline_policy_json" {
  description = "Optional inline policy document (JSON)."
  type        = string
  default     = null
}

variable "permissions_boundary_arn" {
  description = "ARN of the permissions boundary to attach. null attaches none."
  type        = string
  default     = null
}

variable "max_session_duration" {
  type    = number
  default = 3600
}

variable "tags" {
  type    = map(string)
  default = {}
}
