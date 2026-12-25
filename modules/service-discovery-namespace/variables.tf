variable "name_prefix" { type = string }
variable "team_prefix" { type = string }
variable "resource_name" {
  description = "Short label used in the namespace description (e.g. platform-dns)."
  type        = string
}

variable "namespace_name" {
  description = "DNS name of the private namespace, e.g. platform.internal."
  type        = string
}

variable "vpc_id" {
  description = "VPC the namespace's private hosted zone is associated with. The VPC needs DNS support and DNS hostnames enabled."
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
