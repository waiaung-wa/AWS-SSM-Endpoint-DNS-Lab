################################################################################
# Hub VPC 10.0.0.0/16   - SSM interface endpoints (+ resolver inbound in S4)
# Spoke1 VPC 10.1.0.0/16 - instance-1 (+ resolver outbound in S4)
# Both private only: no IGW, no NAT.
################################################################################

resource "aws_vpc" "hub" {
  cidr_block           = var.hub_vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "hub-vpc"
  }
}

resource "aws_subnet" "hub_private" {
  count = length(var.hub_subnet_cidrs)

  vpc_id            = aws_vpc.hub.id
  cidr_block        = var.hub_subnet_cidrs[count.index]
  availability_zone = var.azs[count.index]

  tags = {
    Name = "hub-private-subnet-${count.index + 1}"
  }
}

resource "aws_route_table" "hub_private" {
  vpc_id = aws_vpc.hub.id

  tags = {
    Name = "hub-private-rtb"
  }
}

resource "aws_route_table_association" "hub_private" {
  count = length(var.hub_subnet_cidrs)

  subnet_id      = aws_subnet.hub_private[count.index].id
  route_table_id = aws_route_table.hub_private.id
}

resource "aws_vpc" "spoke1" {
  cidr_block           = var.spoke1_vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "spoke1-vpc"
  }
}

resource "aws_subnet" "spoke1_private" {
  count = length(var.spoke1_subnet_cidrs)

  vpc_id            = aws_vpc.spoke1.id
  cidr_block        = var.spoke1_subnet_cidrs[count.index]
  availability_zone = var.azs[count.index]

  tags = {
    Name = "spoke1-private-subnet-${count.index + 1}"
  }
}

resource "aws_route_table" "spoke1_private" {
  vpc_id = aws_vpc.spoke1.id

  tags = {
    Name = "spoke1-private-rtb"
  }
}

resource "aws_route_table_association" "spoke1_private" {
  count = length(var.spoke1_subnet_cidrs)

  subnet_id      = aws_subnet.spoke1_private[count.index].id
  route_table_id = aws_route_table.spoke1_private.id
}
