################################################################################
# SCENARIO 3 - Route 53 Private Hosted Zones (Hub managed)
#
# One zone per service, named exactly like the public name:
#   ssm.eu-west-1.amazonaws.com
#   ssmmessages.eu-west-1.amazonaws.com
#   ec2messages.eu-west-1.amazonaws.com
# Apex A (alias) record -> the Hub endpoint's own DNS name
#   vpce-xxxx.ssm.eu-west-1.vpce.amazonaws.com  -> 10.0.1.x / 10.0.2.x
#
# Zones are associated with SPOKE1 (where the instance is). The Hub has no
# client instance in this lab, so it does not need them. (Also keeps a
# clean switch to Scenario 4, where the Hub uses the AWS-managed zone.)
################################################################################

resource "aws_route53_zone" "ssm" {
  for_each = local.create_phz ? toset(local.ssm_services) : toset([])

  name    = "${each.key}.${var.region}.amazonaws.com"
  comment = "Scenario 3 - points to hub ${each.key} interface endpoint"

  vpc {
    vpc_id = aws_vpc.spoke1.id
  }

  tags = {
    Name = "phz-${each.key}"
  }
}

resource "aws_route53_record" "ssm" {
  for_each = aws_route53_zone.ssm

  zone_id = each.value.zone_id
  name    = each.value.name
  type    = "A"

  alias {
    name                   = aws_vpc_endpoint.ssm[each.key].dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.ssm[each.key].dns_entry[0].hosted_zone_id
    evaluate_target_health = false
  }
}
