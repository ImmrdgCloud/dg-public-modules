variable "name_prefix" {
  description = "Account-family or organization prefix, e.g. dg-pc."
  type        = string
}

variable "team_prefix" {
  description = "Owning team, e.g. t2-app."
  type        = string
}

variable "environment" {
  description = "Optional environment. When set, names are <name_prefix>-<team_prefix>-<environment>-<resource_name>."
  type        = string
  default     = ""
}

variable "resource_names" {
  description = "One repository per entry, e.g. [\"plane-web\", \"plane-backend\"]."
  type        = set(string)

  validation {
    condition     = alltrue([for r in var.resource_names : can(regex("^[a-z0-9]+(?:[._-][a-z0-9]+)*$", r))])
    error_message = "Use lowercase letters, digits and single . _ - separators."
  }
}

variable "image_tag_mutability" {
  description = "IMMUTABLE (default) or MUTABLE."
  type        = string
  default     = "IMMUTABLE"

  validation {
    condition     = contains(["IMMUTABLE", "MUTABLE"], var.image_tag_mutability)
    error_message = "Must be IMMUTABLE or MUTABLE."
  }
}

variable "scan_on_push" {
  description = "Basic image scanning on push."
  type        = bool
  default     = true
}

variable "kms_key_arn" {
  description = "KMS key for encryption; null uses AES256."
  type        = string
  default     = null
}

variable "keep_image_count" {
  description = "Images kept per repository (older ones expire)."
  type        = number
  default     = 30
}

variable "untagged_expiry_days" {
  description = "Days before untagged images expire."
  type        = number
  default     = 7
}

variable "force_delete" {
  description = "Allow deleting repositories that still contain images."
  type        = bool
  default     = false
}

variable "repository_policy_json" {
  description = "Optional repository policy applied to every repository (e.g. cross-account pull)."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags for all repositories."
  type        = map(string)
  default     = {}
}
