resource "aws_vpc" "libra" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "libra-vpc"
  }
}

# Restrict the VPC default security group by leaving ingress and egress empty
resource "aws_default_security_group" "libra_default" {
  vpc_id = aws_vpc.libra.id

  tags = {
    Name = "libra-default-sg-restricted"
  }
}

resource "aws_cloudwatch_log_group" "vpc_flow_logs" {
  name              = "/aws/vpc/libra-flow-logs"
  retention_in_days = 365
  kms_key_id        = aws_kms_key.libra_s3.arn
}

resource "aws_iam_role" "vpc_flow_logs" {
  name = "libra-vpc-flow-logs-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "vpc-flow-logs.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "vpc_flow_logs" {
  name = "libra-vpc-flow-logs-policy"
  role = aws_iam_role.vpc_flow_logs.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "logs:CreateLogStream",
        "logs:PutLogEvents",
        "logs:DescribeLogGroups",
        "logs:DescribeLogStreams"
      ]
      Resource = "${aws_cloudwatch_log_group.vpc_flow_logs.arn}:*"
    }]
  })
}

resource "aws_flow_log" "libra" {
  iam_role_arn    = aws_iam_role.vpc_flow_logs.arn
  log_destination = aws_cloudwatch_log_group.vpc_flow_logs.arn
  traffic_type    = "ALL"
  vpc_id          = aws_vpc.libra.id
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.libra.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = false

  tags = {
    Name = "libra-public-subnet"
  }
}

resource "aws_subnet" "private" {
  vpc_id                  = aws_vpc.libra.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "ap-south-1a"
  map_public_ip_on_launch = false

  tags = {
    Name = "libra-private-subnet"
  }
}

resource "aws_internet_gateway" "libra" {
  vpc_id = aws_vpc.libra.id

  tags = {
    Name = "libra-igw"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.libra.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.libra.id
  }

  tags = {
    Name = "libra-public-route-table"
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.libra.id

  tags = {
    Name = "libra-private-route-table"
  }
}

resource "aws_route_table_association" "private" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.private.id
}
