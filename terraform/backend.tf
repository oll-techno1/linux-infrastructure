terraform {
  backend "s3" {
    bucket       = "linux-infrastructure-tfstate-603306659499-eun1"
    key          = "linux-infrastructure/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}
