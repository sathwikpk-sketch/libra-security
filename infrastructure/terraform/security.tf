# Remediated security group configuration for Libra (least-privilege network rules)
resource "aws_security_group" "libra_web" {
  name        = "libra-web-security-group"
  description = "Libra application security group with least-privilege rules"
  vpc_id      = aws_vpc.libra.id

  ingress {
    description = "HTTPS access from internal VPC"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  ingress {
    description = "Restricted SSH access from trusted admin IP only"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  ingress {
    description = "Internal Express backend API access within VPC only"
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  ingress {
    description = "Internal MongoDB access within VPC only"
    from_port   = 27017
    to_port     = 27017
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  egress {
    description = "Allow outbound HTTPS traffic within VPC"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  tags = {
    Name = "libra-web-security-group"
  }
}
