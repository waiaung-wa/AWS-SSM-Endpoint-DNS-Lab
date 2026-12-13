output "scenario" {
  value = var.scenario
}

output "private_dns_enabled" {
  value = local.private_dns_enabled
}

output "instance_id" {
  value = aws_instance.instance1.id
}

output "session_command" {
  value = "aws ssm start-session --target ${aws_instance.instance1.id} --region ${var.region} --profile ${var.aws_profile}"
}

output "reboot_command" {
  value = "aws ec2 reboot-instances --instance-ids ${aws_instance.instance1.id} --region ${var.region} --profile ${var.aws_profile}"
}

output "endpoint_ids" {
  value = { for k, v in aws_vpc_endpoint.ssm : k => v.id }
}

output "endpoint_vpce_dns_names" {
  description = "Endpoint-specific DNS names (always resolve to the Hub private IPs)"
  value       = { for k, v in aws_vpc_endpoint.ssm : k => v.dns_entry[0].dns_name }
}

output "phz_zone_ids" {
  description = "Scenario 3 only"
  value       = { for k, v in aws_route53_zone.ssm : k => v.zone_id }
}

output "resolver" {
  description = "Scenario 4 only"
  value = local.create_resolver ? {
    hub_inbound_id     = aws_route53_resolver_endpoint.hub_inbound[0].id
    hub_inbound_ips    = local.hub_resolver_ips
    spoke_outbound_id  = aws_route53_resolver_endpoint.spoke_outbound[0].id
    spoke_outbound_ips = local.spoke_resolver_ips
  } : null
}
