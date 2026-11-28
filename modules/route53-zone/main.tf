locals {
  name = "${var.name_prefix}-${var.team_prefix}-${var.resource_name}"
}

# ──────────────────────────────────────────────────────────────
# Public hosted zone
# ──────────────────────────────────────────────────────────────
resource "aws_route53_zone" "this" {
  name    = var.domain_name
  comment = "Managed by Terraform – ${local.name}"
  tags    = var.tags
}

# ──────────────────────────────────────────────────────────────
# Optional subdomain NS delegation records
# Pass a map like:
#   { "dev" = ["ns-1.awsdns-00.com.", ...], "prod" = [...] }
# to delegate dev.<domain> and prod.<domain> to child-account
# hosted zones.
# ──────────────────────────────────────────────────────────────
resource "aws_route53_record" "subdomain_ns" {
  for_each = var.subdomain_delegations

  zone_id = aws_route53_zone.this.zone_id
  name    = "${each.key}.${var.domain_name}"
  type    = "NS"
  ttl     = 300
  records = each.value
}
