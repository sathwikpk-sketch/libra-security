resource "aws_vpc" "libra" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "libra-vpc"
  }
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
