output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of public subnets, ordered by Availability Zone"
  value = [
    for subnet in module.vpc.public_subnets : subnet
  ]
}

output "subnet_ids_by_tier" {
  description = "Subnet IDs grouped by tier and ordered by Availability Zone"
  value = var.dedicated_subnet_tiers ? {
    public   = module.vpc.public_subnets
    app      = module.vpc.private_subnets
    database = module.vpc.database_subnets
    storage  = module.vpc.intra_subnets
    } : {
    public   = module.vpc.public_subnets
    app      = slice(module.vpc.private_subnets, 0, length(var.app_subnet_cidrs))
    database = slice(module.vpc.private_subnets, length(var.app_subnet_cidrs), length(var.app_subnet_cidrs) + length(var.db_subnet_cidrs))
    storage  = slice(module.vpc.private_subnets, length(var.app_subnet_cidrs) + length(var.db_subnet_cidrs), length(module.vpc.private_subnets))
  }
}

output "vpc_cidr" {
  value = module.vpc.vpc_cidr_block
}

output "route_table_ids" {
  description = "Route table IDs by tier (e.g. for a per-session NAT default route on the app tier)."
  value = {
    public   = module.vpc.public_route_table_ids
    app      = module.vpc.private_route_table_ids
    database = module.vpc.database_route_table_ids
    storage  = module.vpc.intra_route_table_ids
  }
}
