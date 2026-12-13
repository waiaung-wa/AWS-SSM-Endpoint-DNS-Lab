################################################################################
# SCENARIO 4 - Route 53 Resolver (DNS forwarder)
#
# instance-1 -> 10.1.0.2 (spoke VPC resolver)
#   -> forward rule "ssm.eu-west-1.amazonaws.com" matches
#   -> spoke OUTBOUND endpoint (10.1.1.53 / 10.1.2.53)
#   -> over peering -> hub INBOUND endpoint (10.0.1.53 / 10.0.2.53)
#   -> hub VPC resolver, which knows the AWS-managed private zone
#      (private_dns_enabled = true) -> answers 10.0.x.x
################################################################################

# ---------------- Hub: inbound endpoint ----------------

resource "aws_security_group" "hub_resolver" {
  count = local.create_resolver ? 1 : 0

  name        = "hub-resolver-sg"
  description = "DNS from spoke1 outbound resolver"
  vpc_id      = aws_vpc.hub.id

  tags = {
    Name = "hub-resolver-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "hub_resolver_udp" {
  count = local.create_resolver ? 1 : 0

  security_group_id = aws_security_group.hub_resolver[0].id
  cidr_ipv4         = aws_vpc.spoke1.cidr_block
  from_port         = 53
  to_port           = 53
  ip_protocol       = "udp"
  description       = "inbound 53 UDP from spoke1"
}

resource "aws_vpc_security_group_ingress_rule" "hub_resolver_tcp" {
  count = local.create_resolver ? 1 : 0

  security_group_id = aws_security_group.hub_resolver[0].id
  cidr_ipv4         = aws_vpc.spoke1.cidr_block
  from_port         = 53
  to_port           = 53
  ip_protocol       = "tcp"
  description       = "inbound 53 TCP from spoke1"
}

resource "aws_route53_resolver_endpoint" "hub_inbound" {
  count = local.create_resolver ? 1 : 0

  name               = "hub-inbound"
  direction          = "INBOUND"
  security_group_ids = [aws_security_group.hub_resolver[0].id]

  ip_address {
    subnet_id = aws_subnet.hub_private[0].id
    ip        = local.hub_resolver_ips[0]
  }

  ip_address {
    subnet_id = aws_subnet.hub_private[1].id
    ip        = local.hub_resolver_ips[1]
  }

  tags = {
    Name = "hub-inbound"
  }
}

# ---------------- Spoke1: outbound endpoint ----------------

resource "aws_security_group" "spoke_resolver" {
  count = local.create_resolver ? 1 : 0

  name        = "spoke-resolver-sg"
  description = "DNS to hub inbound resolver"
  vpc_id      = aws_vpc.spoke1.id

  tags = {
    Name = "spoke-resolver-sg"
  }
}

resource "aws_vpc_security_group_egress_rule" "spoke_resolver_udp" {
  count = local.create_resolver ? 1 : 0

  security_group_id = aws_security_group.spoke_resolver[0].id
  cidr_ipv4         = aws_vpc.hub.cidr_block
  from_port         = 53
  to_port           = 53
  ip_protocol       = "udp"
  description       = "outbound 53 UDP to hub"
}

resource "aws_vpc_security_group_egress_rule" "spoke_resolver_tcp" {
  count = local.create_resolver ? 1 : 0

  security_group_id = aws_security_group.spoke_resolver[0].id
  cidr_ipv4         = aws_vpc.hub.cidr_block
  from_port         = 53
  to_port           = 53
  ip_protocol       = "tcp"
  description       = "outbound 53 TCP to hub"
}

resource "aws_route53_resolver_endpoint" "spoke_outbound" {
  count = local.create_resolver ? 1 : 0

  name               = "spoke1-outbound"
  direction          = "OUTBOUND"
  security_group_ids = [aws_security_group.spoke_resolver[0].id]

  ip_address {
    subnet_id = aws_subnet.spoke1_private[0].id
    ip        = local.spoke_resolver_ips[0]
  }

  ip_address {
    subnet_id = aws_subnet.spoke1_private[1].id
    ip        = local.spoke_resolver_ips[1]
  }

  tags = {
    Name = "spoke1-outbound"
  }
}

# ---------------- Forward rules (one per SSM service) ----------------

resource "aws_route53_resolver_rule" "forward" {
  for_each = local.create_resolver ? toset(local.ssm_services) : toset([])

  name                 = "forward-${each.key}"
  domain_name          = "${each.key}.${var.region}.amazonaws.com"
  rule_type            = "FORWARD"
  resolver_endpoint_id = aws_route53_resolver_endpoint.spoke_outbound[0].id

  target_ip {
    ip = local.hub_resolver_ips[0]
  }

  target_ip {
    ip = local.hub_resolver_ips[1]
  }

  tags = {
    Name = "forward-${each.key}"
  }

  # The hub inbound endpoint must exist before spokes forward to it
  depends_on = [aws_route53_resolver_endpoint.hub_inbound]
}

resource "aws_route53_resolver_rule_association" "forward" {
  for_each = aws_route53_resolver_rule.forward

  resolver_rule_id = each.value.id
  vpc_id           = aws_vpc.spoke1.id
}
