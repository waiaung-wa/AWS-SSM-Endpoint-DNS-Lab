locals {
  # Scenario 2 and 4 turn on the endpoint's AWS-managed private DNS
  private_dns_enabled = contains([2, 4], var.scenario)

  # Scenario 3 only: self-managed Route 53 private hosted zones
  create_phz = var.scenario == 3

  # Scenario 4 only: Route 53 Resolver inbound + outbound endpoints + rules
  create_resolver = var.scenario == 4

  # SSM endpoints in the Hub (board shows ssm + ssmmessages; ec2messages is
  # added so older SSM Agent versions also work)
  ssm_services = ["ssm", "ssmmessages", "ec2messages"]

  # Fixed resolver IPs like the board: x.x.x.53
  hub_resolver_ips   = [for c in var.hub_subnet_cidrs : cidrhost(c, 53)]    # 10.0.1.53, 10.0.2.53
  spoke_resolver_ips = [for c in var.spoke1_subnet_cidrs : cidrhost(c, 53)] # 10.1.1.53, 10.1.2.53
}
