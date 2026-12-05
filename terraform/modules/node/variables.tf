variable "name" {
  type = string
}

variable "hostname" {
  type = string
}

variable "role" {
  type = string
}

variable "ami_id" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "security_group_ids" {
  type = list(string)
}

variable "private_ip" {
  type = string
}

variable "public_ip" {
  type = bool
}

variable "key_name" {
  type = string
}

variable "user_data" {
  type = string
}
