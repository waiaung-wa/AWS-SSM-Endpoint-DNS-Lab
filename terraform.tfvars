################################################################################
# Change ONLY this line between scenarios, then: terraform apply
#   1 -> 2 -> 3 -> 4
################################################################################
scenario = 1

region      = "eu-west-1"
aws_profile = "default"
azs         = ["eu-west-1a", "eu-west-1b"]

hub_vpc_cidr        = "10.0.0.0/16"
hub_subnet_cidrs    = ["10.0.1.0/24", "10.0.2.0/24"]
spoke1_vpc_cidr     = "10.1.0.0/16"
spoke1_subnet_cidrs = ["10.1.1.0/24", "10.1.2.0/24"]

instance_type = "t3.micro"
