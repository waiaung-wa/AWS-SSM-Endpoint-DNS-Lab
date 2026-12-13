################################################################################
# IAM role / instance profile (session-manager-role)
################################################################################

resource "aws_iam_role" "session_manager" {
  name = "lab-session-manager-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = { Service = "ec2.amazonaws.com" }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.session_manager.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "session_manager" {
  name = "lab-session-manager-profile"
  role = aws_iam_role.session_manager.name
}

################################################################################
# spoke1-sg: no inbound, outbound 443 -> Hub CIDR only
################################################################################

resource "aws_security_group" "spoke1_instance" {
  name        = "spoke1-sg"
  description = "instance-1 - HTTPS to hub endpoints only"
  vpc_id      = aws_vpc.spoke1.id

  tags = {
    Name = "spoke1-sg"
  }
}

resource "aws_vpc_security_group_egress_rule" "spoke1_https_to_hub" {
  security_group_id = aws_security_group.spoke1_instance.id
  cidr_ipv4         = aws_vpc.hub.cidr_block
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  description       = "outbound 443 to hub"
}

################################################################################
# instance-1 - Amazon Linux 2023 (SSM Agent pre-installed), Spoke1 subnet-1
# The instance is NOT replaced when you change scenario. Reboot it after each
# apply so the agent reconnects quickly with fresh DNS.
################################################################################

data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
}

resource "aws_instance" "instance1" {
  ami                    = data.aws_ami.al2023.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.spoke1_private[0].id
  iam_instance_profile   = aws_iam_instance_profile.session_manager.name
  vpc_security_group_ids = [aws_security_group.spoke1_instance.id]

  tags = {
    Name = "instance-1"
  }

  # Keep the same instance across scenarios (new AL2023 releases would
  # otherwise replace it)
  lifecycle {
    ignore_changes = [ami]
  }

  depends_on = [
    aws_route.spoke1_to_hub,
    aws_route.hub_to_spoke1,
  ]
}
