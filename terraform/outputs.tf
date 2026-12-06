output "instances" {
  value = {
    for name, node in module.node : name => {
      instance_id = node.instance_id
      private_ip  = node.private_ip
      public_ip   = node.public_ip
    }
  }
}

output "ssh_user" {
  value = "admin"
}
