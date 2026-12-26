variable "aws_region" {
  type    = string
  default = "eu-north-1"
}

variable "mgmt_cidr" {
  type = string
}

variable "public_key" {
  type = string
}

variable "rocky_custom_ami_id" {
  description = "Optional custom Rocky Linux 9 AMI ID produced by Packer."
  type        = string
  default     = null

  validation {
    condition = (
      var.rocky_custom_ami_id == null ||
      can(regex("^ami-[0-9a-f]+$", var.rocky_custom_ami_id))
    )
    error_message = "rocky_custom_ami_id must be null or a valid AMI ID."
  }
}
