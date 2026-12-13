################################################################################
# hub-sg: inbound 443 from Spoke1 (CIDR, because peered VPC SGs are not used)
################################################################################

resource "aws_security_group" "hub_endpoints" {
  name        = "hub-sg"
  description = "HTTPS from spoke1 to the hub SSM interface endpoints"
  vpc_id      = aws_vpc.hub.id

  tags = {
    Name = "hub-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "hub_https_from_spoke1" {
  security_group_id = aws_security_group.hub_endpoints.id
  cidr_ipv4         = aws_vpc.spoke1.cidr_block
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "inbound 443 from spoke1"
}

################################################################################
# SSM interface endpoints in the Hub
#
# private_dns_enabled:
#   S1 false -> nobody gets a private answer for ssm.eu-west-1.amazonaws.com
#   S2 true  -> only the HUB VPC gets the private answer (AWS-managed zone is
#               associated with the Hub only - NOT shared over peering)
#   S3 false -> we create our own PHZ for the spoke (phz.tf)
#   S4 true  -> Hub answers privately; spoke forwards its queries to the Hub
#               via Route 53 Resolver (resolver.tf)
################################################################################

resource "aws_vpc_endpoint" "ssm" {
  for_each = toset(local.ssm_services)

  vpc_id              = aws_vpc.hub.id
  service_name        = "com.amazonaws.${var.region}.${each.key}"
  vpc_endpoint_type   = "Interface"
  subnet_ids          = aws_subnet.hub_private[*].id
  security_group_ids  = [aws_security_group.hub_endpoints.id]
  private_dns_enabled = local.private_dns_enabled

  tags = {
    Name = "hub-${each.key}-endpoint"
  }
}
