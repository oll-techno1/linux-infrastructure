data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_subnet" "public" {
  ipv6_cidr_block                 = cidrsubnet(aws_vpc.main.ipv6_cidr_block, 16, 0)
  assign_ipv6_address_on_creation = false
  vpc_id                          = aws_vpc.main.id
  cidr_block                      = "10.30.1.0/24"
  availability_zone               = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch         = true

  tags = {
    Name = "linux-infrastructure-public"
  }
}

resource "aws_subnet" "private" {
  ipv6_cidr_block                 = cidrsubnet(aws_vpc.main.ipv6_cidr_block, 16, 1)
  assign_ipv6_address_on_creation = false
  vpc_id                          = aws_vpc.main.id
  cidr_block                      = "10.30.2.0/24"
  availability_zone               = data.aws_availability_zones.available.names[0]

  tags = {
    Name = "linux-infrastructure-private"
  }
}
