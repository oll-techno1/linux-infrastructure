# Rocky Linux 9 Base Image

This directory defines the reproducible Rocky Linux 9 AMI build
for the Linux Infrastructure project.

## Target servers

- db-01
- logs-01

## Build architecture

Packer uses the Amazon EBS builder to create a temporary Rocky Linux 9
EC2 instance. Ansible installs the packages listed in packages.txt.

Packer then creates an AMI from the prepared instance.

The temporary image builder requires outbound access to the Rocky
Linux package repositories and must be reachable by the Packer
controller over SSH.

The production db-01 and logs-01 instances remain private and must
not require direct internet access during first boot or configuration.

## Required tools

- Packer
- Terraform
- Python 3
- Ansible
- Ansible provisioner plugin for Packer
- Amazon EBS plugin for Packer

## Package installation

The packages.txt file is the single source of truth for the Rocky
Linux base image package list.

The Ansible playbook in playbooks/prepare.yml installs those packages.

## Build procedure

From the Packer directory:

1. Initialize Packer plugins.
2. Validate the Packer template.
3. Build the image only during the approved deployment phase.
4. Record the generated AMI ID.
5. Supply the AMI ID to Terraform.

Example commands for the future build phase:

    cd image-builder/rocky/packer
    packer init rocky.pkr.hcl
    packer validate rocky.pkr.hcl
    packer build rocky.pkr.hcl

These commands are documentation only and must not be run until
the project is approved for deployment.

## Security requirements

- Production private instances have no public IP addresses.
- The private subnet has no default internet route.
- nftables is installed in the base image.
- SELinux uses the targeted policy and enforcing mode.
- PostgreSQL is installed in the shared base image but configured and enabled only on db-01.
- No production credentials are stored in the image.
- Temporary builder resources must be cleaned up after image creation.

## Important

This directory defines image preparation and the Packer build.
It does not create production infrastructure by itself.
