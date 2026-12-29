# Linux Infrastructure Automation

A reproducible, security-focused Linux infrastructure project using Terraform, cloud-init, Packer and Ansible on AWS.

## Project overview

The environment contains four Linux servers:

| Server | Operating system | Subnet | Private IPv4 | Public IP | Purpose |
|---|---|---|---|---|---|
| bastion-01 | Ubuntu 24.04 | Public | 10.30.1.10 | Yes | SSH administration jump host |
| app-01 | Ubuntu 24.04 | Public | 10.30.1.20 | Yes | Web application endpoint |
| db-01 | Rocky Linux 9 | Private | 10.30.2.10 | No | PostgreSQL database |
| logs-01 | Rocky Linux 9 | Private | 10.30.2.20 | No | Central log and backup receiver |

## Architecture

- AWS region: eu-north-1
- VPC IPv4 range: 10.30.0.0/16
- Public subnet: 10.30.1.0/24
- Private subnet: 10.30.2.0/24
- Public servers: bastion and application
- Private servers: database and logging
- Private subnet has no default internet route or NAT gateway.
- SSH administration uses the bastion as a jump host.
- Security groups and nftables restrict network access.

## Security features

- Terraform-managed infrastructure using a reusable node module and for_each.
- cloud-init for initial host configuration.
- Ansible for server configuration and hardening.
- SSH password authentication disabled.
- Restricted SSH access through the bastion.
- nftables host firewalls.
- PostgreSQL access restricted to the application server.
- Centralized logging over TCP 6514.
- Automated PostgreSQL backup transfer.
- auditd and AIDE security monitoring.
- AppArmor on Ubuntu and SELinux on Rocky Linux.
- TLS configuration for the web service.

## Repository layout

    .
    ├── ansible/
    │   ├── inventory/
    │   ├── playbooks/
    │   └── roles/
    ├── docs/
    ├── image-builder/
    ├── terraform/
    ├── .github/
    │   └── workflows/
    └── README.md

## Prerequisites

- Terraform >= 1.7
- Python and Ansible Core
- Packer with the required plugins
- AWS credentials and permissions for an explicitly approved deployment
- An SSH key pair and a management public IPv4 CIDR (/32)

## Configuration

1. Copy terraform/terraform.tfvars.example to terraform/terraform.tfvars.
2. Set the management CIDR and SSH public key.
3. Build the Rocky Linux image using the Packer configuration.
4. Set rocky_custom_ami_id to the resulting AMI ID.

The database and logging servers use private subnets without a default internet route. Their required packages must therefore be included in the custom image.

Never commit Terraform state, real variable files, private keys, or credentials.

## Local validation

Terraform commands, run from the terraform directory:

    terraform init -backend=false
    terraform fmt -check -recursive
    terraform validate

Ansible commands, run from the repository root:

    source /tmp/ansible-venv/bin/activate
    export ANSIBLE_HOME=/tmp/ansible-home
    export ANSIBLE_CONFIG="$PWD/ansible/ansible.cfg"
    ansible-playbook -i ansible/inventory/hosts.yml ansible/playbooks/site.yml --syntax-check

Ansible syntax validation checks playbook structure. It does not connect to servers or prove that every task works at runtime.

## Deployment and verification

Deployment is a separate, explicitly approved stage. Before creating AWS resources:

1. Complete local validation.
2. Build and record the custom Rocky Linux AMI.
3. Review Terraform configuration and proposed infrastructure changes.
4. Obtain explicit deployment approval.
5. Apply Ansible configuration after the servers are available.
6. Verify network isolation, SSH access, web TLS, PostgreSQL access, centralized logging, backup restoration, and AIDE archival.
7. Check Ansible idempotence and clean up resources when testing is complete.

## Known implementation note

The Terraform IPv6 prefix is fd30:30::/48, matching the assignment brief.

## Note on Deployment Testing

Unfortunately, I was unable to complete a live AWS deployment test because the AWS starting credits I had expected to use were unexpectedly unavailable. This prevented me from testing the complete environment on actual AWS infrastructure.

I apologize for this limitation. I have nevertheless completed the available configuration checks, syntax checks, security scans and CI validation. These checks passed, but I cannot claim that the full environment has been verified through a live deployment.

Thank you for your understanding.
