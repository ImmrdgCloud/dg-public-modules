locals {
  full_name = "${var.name_prefix}-${var.team_prefix}-${var.resource_name}"
  private_subnets = var.dedicated_subnet_tiers ? var.app_subnet_cidrs : concat(
    var.app_subnet_cidrs,
    var.db_subnet_cidrs,
    var.storage_subnet_cidrs,
  )

  # "us-east-1a" -> "a"; subnet names: <vpc name without -vpc>-<tier>-<az letter>.
  az_letters = [for az in var.availability_zones : substr(az, length(az) - 1, 1)]
  tier_names = {
    for tier, cidrs in {
      public  = var.public_subnet_cidrs
      app     = var.app_subnet_cidrs
      db      = var.db_subnet_cidrs
      storage = var.storage_subnet_cidrs
    } : tier => [for i, _ in cidrs : "${trimsuffix(local.full_name, "-vpc")}-${tier}-${element(local.az_letters, i)}"]
  }
}

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"

  name = local.full_name
  cidr = var.vpc_cidr
  azs  = var.availability_zones

  public_subnets  = var.public_subnet_cidrs
  private_subnets = local.private_subnets

  # Dedicated tiers (opt-in). Names only change when enabled.
  database_subnets                   = var.dedicated_subnet_tiers ? var.db_subnet_cidrs : []
  intra_subnets                      = var.dedicated_subnet_tiers ? var.storage_subnet_cidrs : []
  create_database_subnet_group       = false # owned by the workload (e.g. its RDS module)
  create_database_subnet_route_table = var.dedicated_subnet_tiers
  public_subnet_names                = var.dedicated_subnet_tiers ? local.tier_names.public : []
  private_subnet_names               = var.dedicated_subnet_tiers ? local.tier_names.app : []
  database_subnet_names              = var.dedicated_subnet_tiers ? local.tier_names.db : []
  intra_subnet_names                 = var.dedicated_subnet_tiers ? local.tier_names.storage : []
  public_subnet_tags                 = var.dedicated_subnet_tiers ? { Tier = "public" } : {}
  private_subnet_tags                = var.dedicated_subnet_tiers ? { Tier = "app" } : {}
  database_subnet_tags               = var.dedicated_subnet_tiers ? { Tier = "db" } : {}
  intra_subnet_tags                  = var.dedicated_subnet_tiers ? { Tier = "storage" } : {}

  enable_dns_hostnames = true
  enable_dns_support   = true
  enable_nat_gateway   = false

  tags = {
    ManagedBy = "terraform"
    Project   = var.resource_name
  }
}

moved {
  from = aws_vpc.shared_services
  to   = module.vpc.aws_vpc.this[0]
}

moved {
  from = aws_internet_gateway.shared_services
  to   = module.vpc.aws_internet_gateway.this[0]
}

# Free gateway endpoint: S3 traffic from private tiers stays off the NAT.
resource "aws_vpc_endpoint" "s3" {
  count = var.enable_s3_gateway_endpoint ? 1 : 0

  vpc_id            = module.vpc.vpc_id
  service_name      = "com.amazonaws.${var.aws_region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids = concat(
    module.vpc.private_route_table_ids,
    module.vpc.database_route_table_ids,
    module.vpc.intra_route_table_ids,
  )

  tags = {
    Name      = "${local.full_name}-s3"
    ManagedBy = "terraform"
    Project   = var.resource_name
  }
}
