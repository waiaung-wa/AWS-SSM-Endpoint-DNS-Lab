################################################################################
# THE LAB SWITCH - change this in terraform.tfvars, then terraform apply
#
#   1 = private_dns_enabled = false                       -> FAIL
#   2 = private_dns_enabled = true                        -> FAIL (from spoke)
#   3 = Route 53 Private Hosted Zone (spoke associated)   -> OK
#   4 = Route 53 Resolver inbound/outbound + forward rule -> OK
################################################################################

variable "scenario" {
  description = "Which board scenario to build: 1, 2, 3 or 4"
  type        = number
  default     = 1

  validation {
    condition     = contains([1, 2, 3, 4], var.scenario)
    error_message = "scenario must be 1, 2, 3 or 4."
  }
}

variable "region" {
  description = "Ireland"
  type        = string
  default     = "eu-west-1"
}

variable "aws_profile" {
  description = "AWS CLI profile"
  type        = string
  default     = "default"
}

variable "azs" {
  description = "Two AZs (Route 53 Resolver endpoints need 2 subnets)"
  type        = list(string)
  default     = ["eu-west-1a", "eu-west-1b"]
}

variable "hub_vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "hub_subnet_cidrs" {
  type    = list(string)
  default = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "spoke1_vpc_cidr" {
  type    = string
  default = "10.1.0.0/16"
}

variable "spoke1_subnet_cidrs" {
  type    = list(string)
  default = ["10.1.1.0/24", "10.1.2.0/24"]
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}
