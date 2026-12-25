variable "name" {
  description = "Repository name. Used as-is (GitHub repository names are not prefixed)."
  type        = string
}

variable "description" {
  type    = string
  default = ""
}

variable "visibility" {
  type    = string
  default = "private"

  validation {
    condition     = contains(["public", "private", "internal"], var.visibility)
    error_message = "visibility must be public, private or internal."
  }
}

variable "homepage_url" {
  type    = string
  default = ""
}

variable "topics" {
  type    = list(string)
  default = []
}

variable "has_issues" {
  type    = bool
  default = true
}

variable "has_wiki" {
  type    = bool
  default = false
}

variable "has_projects" {
  type    = bool
  default = false
}

variable "has_discussions" {
  type    = bool
  default = false
}

variable "is_template" {
  type    = bool
  default = false
}

variable "archived" {
  type    = bool
  default = false
}

variable "delete_branch_on_merge" {
  type    = bool
  default = true
}

variable "allow_merge_commit" {
  type    = bool
  default = true
}

variable "allow_squash_merge" {
  type    = bool
  default = true
}

variable "allow_rebase_merge" {
  type    = bool
  default = true
}

variable "allow_auto_merge" {
  type    = bool
  default = false
}

variable "vulnerability_alerts" {
  type    = bool
  default = true
}

variable "auto_init" {
  description = "Create an initial commit when Terraform creates the repo. Has no effect on imported repos."
  type        = bool
  default     = true
}

variable "default_branch" {
  description = "Default branch name. Used as the branch protection pattern."
  type        = string
  default     = "main"
}

variable "actions_access_level" {
  description = "Who can use this repo's Actions workflows/actions: none, user, organization or enterprise. null leaves it unmanaged."
  type        = string
  default     = null

  validation {
    condition     = var.actions_access_level == null ? true : contains(["none", "user", "organization", "enterprise"], var.actions_access_level)
    error_message = "actions_access_level must be none, user, organization or enterprise."
  }
}

variable "branch_protection" {
  description = "Protection for the default branch, or null for none. Requires a public repo or a paid GitHub plan."
  type = object({
    required_approving_review_count = optional(number, 1)
    enforce_admins                  = optional(bool, false)
    required_status_checks          = optional(list(string), [])
    allows_force_pushes             = optional(bool, false)
  })
  default = null
}

variable "environments" {
  description = <<-EOT
    GitHub environments, keyed by name. `branches` restricts which branches can
    deploy to the environment (empty = any branch). Required reviewers are not
    included: they need a public repo or a paid plan.
  EOT
  type = map(object({
    branches = optional(list(string), [])
  }))
  default = {}
}
