variable "name_prefix" {
  description = "Account-family or organization prefix, e.g. dg-pc."
  type        = string
}

variable "team_prefix" {
  description = "Owning team, e.g. t0-deploy-setup."
  type        = string
}

variable "environment" {
  description = "Optional environment. When set, names are <name_prefix>-<team_prefix>-<environment>-<resource_name>."
  type        = string
  default     = ""
}

variable "resource_name" {
  description = "Resource-specific name, e.g. bastion."
  type        = string
  default     = "bastion"
}

variable "vpc_id" {
  description = "VPC for the bastion's security group."
  type        = string
}

variable "subnet_id" {
  description = "Subnet for the instance. It must reach SSM: a public subnet (with associate_public_ip_address), a NAT, or SSM interface endpoints."
  type        = string
}

variable "associate_public_ip_address" {
  description = "Give the instance a public IPv4 address (needed in a public subnet without NAT or SSM endpoints). No inbound rules are opened."
  type        = bool
  default     = true
}

variable "instance_profile_name" {
  description = "Instance profile for the bastion. Its role needs AmazonSSMManagedInstanceCore (or equivalent) for Session Manager."
  type        = string
}

variable "targets" {
  description = "Private endpoints the bastion forwards to, keyed by a label: the target's security group and port. Egress (bastion) and ingress (target) rules are created for each."
  type = map(object({
    security_group_id = string
    port              = number
  }))
  default = {}
}

variable "instance_type" {
  description = "Instance type. The default AMI is arm64, so use a Graviton type."
  type        = string
  default     = "t4g.nano"
}

variable "ami_ssm_parameter" {
  description = "Public SSM parameter holding the AMI ID (Amazon Linux 2023 ships the SSM agent)."
  type        = string
  default     = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-arm64"
}

variable "root_volume_size" {
  description = "Root volume size in GiB."
  type        = number
  default     = 8
}

variable "tags" {
  description = "Tags for all resources."
  type        = map(string)
  default     = {}
}
