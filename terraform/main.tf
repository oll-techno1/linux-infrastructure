provider "aws" {
  region = var.aws_region
}

#tfsec:ignore:aws-ec2-require-vpc-flow-logs-for-all-vpcs:Flow Logs may create recurring costs; host audit and centralised logging are configured.
resource "aws_vpc" "main" {
  #checkov:skip=CKV2_AWS_11:VPC Flow Logs may create recurring CloudWatch or S3 costs; host-level audit and centralised logging are configured.
  cidr_block           = "10.30.0.0/16"
  ipv6_ipam_pool_id    = aws_vpc_ipam_pool.private_ipv6.id
  ipv6_netmask_length  = 48
  enable_dns_support   = true
  enable_dns_hostnames = true

  depends_on = [
    aws_vpc_ipam_pool_cidr.private_ipv6
  ]

  tags = {
    Name = "linux-infrastructure-vpc"
  }
}

locals {
  nodes = {
    bastion = {
      hostname      = "bastion-01"
      role          = "bastion"
      ami_id        = data.aws_ami.ubuntu.id
      instance_type = "t3.micro"
      subnet_id     = aws_subnet.public.id
      security_groups = [
        aws_security_group.bastion.id
      ]
      private_ip   = "10.30.1.10"
      ipv6_address = "fd30:30:0:0::10"
      public_ip    = true
    }

    app = {
      hostname      = "app-01"
      role          = "app"
      ami_id        = data.aws_ami.ubuntu.id
      instance_type = "t3.micro"
      subnet_id     = aws_subnet.public.id
      security_groups = [
        aws_security_group.app.id
      ]
      private_ip   = "10.30.1.20"
      ipv6_address = "fd30:30:0:0::20"
      public_ip    = true
    }

    db = {
      hostname      = "db-01"
      role          = "db"
      ami_id        = coalesce(var.rocky_custom_ami_id, data.aws_ami.rocky.id)
      instance_type = "t3.micro"
      subnet_id     = aws_subnet.private.id
      security_groups = [
        aws_security_group.db.id
      ]
      private_ip   = "10.30.2.10"
      ipv6_address = "fd30:30:1:0::10"
      public_ip    = false
    }

    logs = {
      hostname      = "logs-01"
      role          = "logs"
      ami_id        = coalesce(var.rocky_custom_ami_id, data.aws_ami.rocky.id)
      instance_type = "t3.micro"
      subnet_id     = aws_subnet.private.id
      security_groups = [
        aws_security_group.logs.id
      ]
      private_ip   = "10.30.2.20"
      ipv6_address = "fd30:30:1:0::20"
      public_ip    = false
    }
  }
}

module "node" {
  for_each = local.nodes
  source   = "./modules/node"

  name               = each.key
  hostname           = each.value.hostname
  role               = each.value.role
  ami_id             = each.value.ami_id
  instance_type      = each.value.instance_type
  subnet_id          = each.value.subnet_id
  security_group_ids = each.value.security_groups
  private_ip         = each.value.private_ip
  ipv6_address       = each.value.ipv6_address
  public_ip          = each.value.public_ip
  key_name           = aws_key_pair.project.key_name
  user_data = templatefile("${path.module}/templates/cloud-init.yaml.tftpl", {
    hostname    = each.value.hostname
    admin_group = contains(["bastion", "app"], each.key) ? "sudo" : "wheel"
    public_key  = var.public_key
    nftables_config = templatefile("${path.module}/templates/nftables-${each.key}.conf", {
      mgmt_cidr = var.mgmt_cidr
      nodes = {
        for name, node in local.nodes : name => {
          private_ip   = node.private_ip
          ipv6_address = node.ipv6_address
        }
      }
    })
  })
}

resource "aws_default_security_group" "default" {
  vpc_id  = aws_vpc.main.id
  ingress = []
  egress  = []

  tags = {
    Name = "linux-infrastructure-default-deny"
  }
}
