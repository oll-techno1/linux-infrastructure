resource "aws_key_pair" "project" {
  key_name   = "linux-infrastructure-key"
  public_key = var.public_key

  tags = {
    Name = "linux-infrastructure-key"
  }
}
