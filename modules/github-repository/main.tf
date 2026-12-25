# One GitHub repository with its settings, optional Actions access level and
# optional default-branch protection.
#
# To adopt an existing repository, the root module adds an import block for
# `module.<name>.github_repository.this` (and for the access level, if set).

resource "github_repository" "this" {
  name         = var.name
  description  = var.description
  visibility   = var.visibility
  homepage_url = var.homepage_url
  topics       = var.topics

  has_issues      = var.has_issues
  has_wiki        = var.has_wiki
  has_projects    = var.has_projects
  has_discussions = var.has_discussions
  is_template     = var.is_template
  archived        = var.archived

  delete_branch_on_merge = var.delete_branch_on_merge
  allow_merge_commit     = var.allow_merge_commit
  allow_squash_merge     = var.allow_squash_merge
  allow_rebase_merge     = var.allow_rebase_merge
  allow_auto_merge       = var.allow_auto_merge

  auto_init = var.auto_init

  lifecycle {
    prevent_destroy = true # a destroy would delete the repository and its history
  }
}

# Replaces the deprecated github_repository.vulnerability_alerts argument.
resource "github_repository_vulnerability_alerts" "this" {
  repository = github_repository.this.name
  enabled    = var.vulnerability_alerts
}

resource "github_actions_repository_access_level" "this" {
  count = var.actions_access_level == null ? 0 : 1

  repository   = github_repository.this.name
  access_level = var.actions_access_level
}

resource "github_branch_protection" "default" {
  count = var.branch_protection == null ? 0 : 1

  repository_id       = github_repository.this.node_id
  pattern             = var.default_branch
  enforce_admins      = var.branch_protection.enforce_admins
  allows_force_pushes = var.branch_protection.allows_force_pushes

  required_pull_request_reviews {
    required_approving_review_count = var.branch_protection.required_approving_review_count
  }

  dynamic "required_status_checks" {
    for_each = length(var.branch_protection.required_status_checks) > 0 ? [1] : []
    content {
      strict   = true
      contexts = var.branch_protection.required_status_checks
    }
  }
}

resource "github_repository_environment" "this" {
  for_each = var.environments

  repository  = github_repository.this.name
  environment = each.key

  dynamic "deployment_branch_policy" {
    for_each = length(each.value.branches) > 0 ? [1] : []
    content {
      protected_branches     = false
      custom_branch_policies = true
    }
  }
}

resource "github_repository_environment_deployment_policy" "this" {
  for_each = merge([
    for env, cfg in var.environments : {
      for branch in cfg.branches : "${env}/${branch}" => { environment = env, branch = branch }
    }
  ]...)

  repository     = github_repository.this.name
  environment    = github_repository_environment.this[each.value.environment].environment
  branch_pattern = each.value.branch
}
