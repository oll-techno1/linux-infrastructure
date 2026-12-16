resource "aws_instance" "this" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = var.security_group_ids
  private_ip                  = var.private_ip
  ipv6_addresses              = [var.ipv6_address]
  associate_public_ip_address = var.public_ip
  key_name                    = var.key_name
  user_data                   = var.user_data

  tags = {
    Name     = var.name
    Hostname = var.hostname
    Role     = var.role
    Project  = "linux-infrastructure"
  }
}
