# Requirements-to-Implementation Mapping

This document maps the assignment requirements to the project implementation and current verification status.

| Requirement | Implementation | Evidence / location | Status |
|---|---|---|---|
| AWS deployment in eu-north-1 | AWS provider region variable | terraform/variables.tf, terraform/main.tf | Implemented; deployment pending |
| Four Linux servers | Bastion, application, database and logging nodes | terraform/main.tf | Implemented |
| Ubuntu 24.04 servers | Ubuntu AMI data source for bastion and app | terraform/images.tf | Implemented |
| Rocky Linux 9 servers | Rocky AMI data source and custom AMI option | terraform/images.tf, terraform/main.tf, image-builder/ | Implemented; custom image build pending |
| IPv4 VPC 10.30.0.0/16 | VPC and subnet definitions | terraform/main.tf, terraform/network.tf | Implemented |
| Public and private subnets | Separate subnet and route-table resources | terraform/network.tf, terraform/routes.tf | Implemented |
| IPv6 addressing | IPAM allocation and fixed node addresses | terraform/ipam.tf, terraform/main.tf | Implemented; prefix deviation remains |
| Bastion-only administration | Management CIDR SSH rule and ProxyJump inventory | terraform/security.tf, ansible/inventory/hosts.yml | Configured; runtime test pending |
| No public database or logging IP | Private subnet instances without public IP assignment | terraform/main.tf | Implemented |
| Database without internet route | Private route table has no default route | terraform/routes.tf | Implemented |
| Terraform version >= 1.7 | Terraform version constraint | terraform/versions.tf | Implemented |
| Reusable Terraform module with for_each | Node module instantiated using local.nodes | terraform/main.tf, terraform/modules/node/ | Implemented |
| cloud-init initialization | Instance user-data template | terraform/templates/cloud-init.yaml.tftpl | Implemented |
| Ansible configuration management | Multi-play site playbook and roles | ansible/playbooks/site.yml, ansible/roles/ | Syntax validated |
| No remote-exec or local-exec provisioners | Infrastructure configuration uses cloud-init and Ansible | terraform/ | Source audit passed |
| Hand-written nftables | Per-server nftables templates | terraform/templates/nftables-*.conf | Implemented; runtime test pending |
| Encrypted S3 Terraform backend | S3 backend with encryption and state locking | terraform/backend.tf | Configured |
| SSH hardening | Dedicated SSH role | ansible/roles/ssh/ | Implemented; runtime test pending |
| SELinux and AppArmor | Mandatory access role | ansible/roles/mandatory_access/ | Implemented; runtime test pending |
| Audit logging | auditd role | ansible/roles/auditd/ | Implemented; runtime test pending |
| AIDE integrity monitoring | AIDE role and off-node archive workflow | ansible/roles/aide/, ansible/roles/aide_archive/ | Implemented; runtime test pending |
| Web service and TLS | Web role and internal certificate configuration | ansible/roles/web/, ansible/roles/ca_trust/ | Implemented; runtime test pending |
| PostgreSQL | Database role and backup configuration | ansible/roles/postgresql/ | Implemented; runtime test pending |
| Centralized logging | Logging receiver and client roles | ansible/roles/logging/, ansible/roles/logging_client/ | Implemented; runtime test pending |
| Automated database backups | PostgreSQL backup automation and restricted receiver | ansible/roles/postgresql/, ansible/roles/backup_receiver/ | Implemented; restore test pending |
| Terraform formatting and validation | fmt and validate commands | Local Terraform validation | Passed |
| Ansible syntax validation | Playbook syntax check | ansible/playbooks/site.yml | Passed |
| CI pipeline | Terraform fmt/init/validate and Ansible syntax checks | .github/workflows/ci.yml | Baseline workflow written; scanner integration pending |
| Architecture documentation | System architecture document | docs/architecture.md | Written |
| Architecture decisions | Four architecture decision records | docs/adr/ | Written; final review pending |
| Runtime acceptance tests | Network, SSH, TLS, database, logging and backup tests | Deployment test evidence | Pending |

## Known deviations and remaining work

1. The assignment specifies IPv6 prefix fd30:30::/48, while the current implementation uses fd80:30::/48.
2. The custom Rocky Linux AMI must be built and tested.
3. Runtime behavior has not yet been verified through a complete deployment.
4. Extend CI with the remaining requested security and linting checks, then review the workflow.

## Verification principle

A Terraform validation or Ansible syntax check does not prove that deployed services work. Runtime requirements must be supported by test evidence after an explicitly approved deployment.
