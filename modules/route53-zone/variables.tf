variable "domain_name" {
  description = "The domain name for the hosted zone (e.g. example.com)."
  type        = string
}

variable "name_prefix" { type = string }
variable "team_prefix" { type = string }
variable "resource_name" {
  description = "Resource name used in the naming convention."
  type        = string
  default     = "dns"
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "subdomain_delegations" {
  description = "Map of subdomain prefix → list of NS records for delegation to child-account zones."
  type        = map(list(string))
  default     = {}
}
