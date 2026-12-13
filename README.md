# AWS SSM Interface Endpoint DNS Lab

Terraform lab showing how a spoke VPC can use SSM interface endpoints hosted in a central hub VPC over VPC peering, and why DNS is the key part.

## Architecture

- **Hub VPC** `10.0.0.0/16` — SSM interface endpoints (`ssm`, `ssmmessages`, `ec2messages`)
- **Spoke1 VPC** `10.1.0.0/16` — private EC2 instance (Amazon Linux 2023)
- VPC peering between Hub and Spoke1
- No Internet Gateway, no NAT Gateway, no public IPs
- Region: `eu-west-1`

## Scenarios

Set the scenario in `terraform.tfvars`:

```hcl
scenario = 1
```

| Scenario | Configuration | Session Manager from Spoke1 |
|---|---|---|
| 1 | `private_dns_enabled = false` | ❌ Fails |
| 2 | `private_dns_enabled = true` | ❌ Fails |
| 3 | Route 53 Private Hosted Zones associated with Spoke1 | ✅ Works |
| 4 | Route 53 Resolver inbound/outbound endpoints + forward rules | ✅ Works |

VPC peering connects the networks but does not share DNS. Scenarios 3 and 4 show two ways to make the spoke resolve the SSM service names to the hub endpoint private IPs.

## Project Structure

| File | Description |
|---|---|
| `vpc.tf` | Hub and Spoke VPCs, subnets, route tables |
| `peering.tf` | VPC peering and routes |
| `endpoints.tf` | Interface endpoints and security group |
| `compute.tf` | IAM role, security group, EC2 instance |
| `phz.tf` | Route 53 Private Hosted Zones (Scenario 3) |
| `resolver.tf` | Route 53 Resolver endpoints and rules (Scenario 4) |
| `locals.tf` | Scenario switches |

## Prerequisites

- Terraform >= 1.5
- AWS CLI v2
- Session Manager plugin

## Usage

```bash
terraform init
terraform apply
```

To switch scenarios, change `scenario` in `terraform.tfvars` and run `terraform apply` again. Reboot the instance after each change and wait a few minutes before testing.

## Testing

```bash
aws ssm describe-instance-information --region eu-west-1
aws ssm start-session --target <instance-id> --region eu-west-1
```

Inside the instance:

```bash
nslookup ssm.eu-west-1.amazonaws.com
```

## References

- [Centralize access using VPC interface endpoints](https://aws.amazon.com/blogs/networking-and-content-delivery/centralize-access-using-vpc-interface-endpoints/)
- [AWS Systems Manager endpoints](https://docs.aws.amazon.com/general/latest/gr/ssm.html)
- [Route 53 Resolver](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/resolver.html)