################################################################################
# Peering Hub <-> Spoke1 (same account, same region -> auto_accept)
################################################################################

resource "aws_vpc_peering_connection" "hub_spoke1" {
  vpc_id      = aws_vpc.hub.id
  peer_vpc_id = aws_vpc.spoke1.id
  auto_accept = true

  tags = {
    Name = "pcx-hub-spoke1"
  }
}

# Hub rtb:    10.1.0.0/16 -> pcx
resource "aws_route" "hub_to_spoke1" {
  route_table_id            = aws_route_table.hub_private.id
  destination_cidr_block    = aws_vpc.spoke1.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.hub_spoke1.id
}

# Spoke1 rtb: 10.0.0.0/16 -> pcx
resource "aws_route" "spoke1_to_hub" {
  route_table_id            = aws_route_table.spoke1_private.id
  destination_cidr_block    = aws_vpc.hub.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.hub_spoke1.id
}
