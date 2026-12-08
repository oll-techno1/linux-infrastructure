data "aws_region" "current" {}

resource "aws_vpc_ipam" "main" {
  tier = "free"
  operating_regions {
    region_name = data.aws_region.current.region
  }

  tags = {
    Name = "linux-infrastructure-ipam"
  }
}

resource "aws_vpc_ipam_pool" "private_ipv6" {
  address_family = "ipv6"
  ipam_scope_id  = aws_vpc_ipam.main.private_default_scope_id
  locale         = data.aws_region.current.region

  description = "Private IPv6 ULA pool"

  tags = {
    Name = "linux-infrastructure-ipv6-pool"
  }
}

resource "aws_vpc_ipam_pool_cidr" "private_ipv6" {
  ipam_pool_id = aws_vpc_ipam_pool.private_ipv6.id
  cidr         = "fd80:30::/48"
}
