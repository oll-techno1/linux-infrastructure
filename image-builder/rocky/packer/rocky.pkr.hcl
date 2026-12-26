packer {
  required_plugins {
    amazon = {
      source  = "github.com/hashicorp/amazon"
      version = ">= 1.3.0"
    }

    ansible = {
      source  = "github.com/hashicorp/ansible"
      version = ">= 1.1.4"
    }
  }
}

variable "aws_region" {
  type    = string
  default = "eu-north-1"
}

variable "ami_name_prefix" {
  type    = string
  default = "linux-infrastructure-rocky9"
}

variable "subnet_id" {
  type        = string
  description = "Subnet used by the temporary Packer builder."
  default     = null
}

variable "security_group_id" {
  type        = string
  description = "Security group used by the temporary Packer builder."
  default     = null
}

variable "associate_public_ip_address" {
  type        = bool
  description = "Whether the temporary Packer builder receives a public IPv4 address."
  default     = true
}

source "amazon-ebs" "rocky" {
  region        = var.aws_region
  instance_type = "t3.micro"

  subnet_id                   = var.subnet_id
  security_group_id           = var.security_group_id
  associate_public_ip_address = var.associate_public_ip_address

  ami_name        = "${var.ami_name_prefix}-{{timestamp}}"
  ami_description = "Rocky Linux 9 base image for Linux Infrastructure"

  source_ami_filter {
    filters = {
      name                = "Rocky-9-EC2-Base-9.*.*"
      architecture        = "x86_64"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }

    owners      = ["792107900819"]
    most_recent = true
  }

  ssh_username = "rocky"

  tags = {
    Project = "linux-infrastructure"
    OS      = "Rocky Linux 9"
    Managed = "Packer"
  }
}

build {
  name    = "rocky-linux-infrastructure"
  sources = ["source.amazon-ebs.rocky"]

  provisioner "ansible" {
    playbook_file = "${path.root}/../playbooks/prepare.yml"
    user          = "rocky"
    use_proxy     = false
  }
}
