# SSM-only bastion: a small EC2 instance used as a port-forwarding hop
# (AWS-StartPortForwardingSessionToRemoteHost) to private endpoints such as RDS.
# No SSH key and no inbound rules; the SSM agent connects out over HTTPS.
# Place it in a public subnet (public IP, internet gateway) when the VPC has no
# NAT and no SSM interface endpoints.
#
# For every entry in var.targets the module opens egress from the bastion's
# security group and adds the matching ingress rule on the target group.

locals {
  # <name_prefix>-<team_prefix>[-<environment>]-<resource_name>
  name = join("-", compact([var.name_prefix, var.team_prefix, var.environment, var.resource_name]))
}

data "aws_ssm_parameter" "ami" {
  name = var.ami_ssm_parameter
}

data "aws_iam_policy_document" "assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "this" {
  name                 = local.name
  description          = "SSM Session Manager for ${local.name}"
  assume_role_policy   = data.aws_iam_policy_document.assume.json
  permissions_boundary = var.permissions_boundary_arn
  tags                 = var.tags
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.this.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "this" {
  name = local.name
  role = aws_iam_role.this.name
  tags = var.tags
}

resource "aws_security_group" "this" {
  name        = "${local.name}-sg"
  description = "SSM bastion ${local.name} - no inbound"
  vpc_id      = var.vpc_id
  tags        = merge(var.tags, { Name = "${local.name}-sg" })
}

resource "aws_vpc_security_group_egress_rule" "https" {
  security_group_id = aws_security_group.this.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "SSM, EC2 messages, package repos"
}

resource "aws_vpc_security_group_egress_rule" "target" {
  for_each = var.targets

  security_group_id            = aws_security_group.this.id
  referenced_security_group_id = each.value.security_group_id
  from_port                    = each.value.port
  to_port                      = each.value.port
  ip_protocol                  = "tcp"
  description                  = "To ${each.key}"
}

resource "aws_vpc_security_group_ingress_rule" "target" {
  for_each = var.targets

  security_group_id            = each.value.security_group_id
  referenced_security_group_id = aws_security_group.this.id
  from_port                    = each.value.port
  to_port                      = each.value.port
  ip_protocol                  = "tcp"
  description                  = "From bastion ${local.name}"
}

resource "aws_instance" "this" {
  ami                         = data.aws_ssm_parameter.ami.value
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.this.id]
  iam_instance_profile        = aws_iam_instance_profile.this.name
  associate_public_ip_address = var.associate_public_ip_address

  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = var.root_volume_size
    encrypted   = true
  }

  tags        = merge(var.tags, { Name = local.name })
  volume_tags = merge(var.tags, { Name = local.name })

  lifecycle {
    # A newer AMI must not replace a running bastion; taint it to refresh.
    ignore_changes = [ami]
  }
}
