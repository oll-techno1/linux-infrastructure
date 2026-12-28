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
  ebs_optimized               = true

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  root_block_device {
    encrypted = true
  }

  #checkov:skip=CKV_AWS_126:Detailed monitoring adds recurring cost; standard monitoring is retained for this Free Tier project.
  #checkov:skip=CKV2_AWS_41:Instances do not require AWS API permissions; no IAM role follows least privilege.

  tags = {
    Name     = var.name
    Hostname = var.hostname
    Role     = var.role
    Project  = "linux-infrastructure"
  }
}
