# System Architecture

## 1. Overview

The project provisions a four-server Linux environment in AWS using Terraform, cloud-init, Packer and Ansible.

The infrastructure is divided into public and private network segments. Administrative access is routed through a dedicated bastion host. Application, database and logging responsibilities are separated across individual servers.

## 2. AWS network

| Component | Configuration |
|---|---|
| Region | eu-north-1 |
| VPC IPv4 | 10.30.0.0/16 |
| Public subnet | 10.30.1.0/24 |
| Private subnet | 10.30.2.0/24 |
| Public routing | IPv4 default route through Internet Gateway |
| Private routing | No default internet route |
| NAT gateway | Not configured |

Both subnets receive an IPv6 /64 allocation from the VPC IPv6 range. IPv6 addresses are assigned explicitly to instances rather than automatically on subnet creation.

The route tables currently configure IPv4 routing only. No IPv6 internet route is configured.

## 3. Server layout

| Hostname | Operating system | Private IPv4 | Subnet | Public IPv4 |
|---|---|---|---|---|
| bastion-01 | Ubuntu 24.04 | 10.30.1.10 | Public | Yes |
| app-01 | Ubuntu 24.04 | 10.30.1.20 | Public | Yes |
| db-01 | Rocky Linux 9 | 10.30.2.10 | Private | No |
| logs-01 | Rocky Linux 9 | 10.30.2.20 | Private | No |

All instances use the t3.micro instance type in the current Terraform configuration.

## 4. Network traffic and security boundaries

### Bastion

- Accepts SSH on TCP port 22 only from the configured management CIDR.
- Provides the administrative jump-host path to private servers.
- Has outbound access to the private VPC network and HTTP/HTTPS for package updates.

### Application server

- Accepts HTTP on TCP port 80 from the IPv4 internet.
- Accepts HTTPS on TCP port 443 from the IPv4 internet.
- Accepts SSH only from the bastion security group.
- Communicates with the database over the private network.
- Sends logs to the centralized logging server.

### Database server

- Runs PostgreSQL.
- Accepts TCP port 5432 only from the application security group.
- Accepts SSH only from the bastion security group.
- Sends logs to logs-01 over TCP 6514.
- Transfers backups to logs-01 over SSH/SFTP on TCP 22.
- Has no public IPv4 address and no default internet route.

### Logging server

- Receives logs over TCP 6514 from the bastion, application and database security groups.
- Accepts administrative SSH from the bastion.
- Accepts backup transfers over SSH/SFTP from the database security group.
- Has no public IPv4 address and no default internet route.

## 5. Administrative access

Administrators connect to bastion-01 using SSH.

Private hosts are reached through the bastion using SSH ProxyJump. Direct public SSH access to the database and logging servers is not provided.

## 6. Host-level firewall

Each server receives an nftables configuration through cloud-init.

The host firewalls provide an additional security layer alongside AWS security groups. Rules are tailored to each server role and restrict unnecessary inbound and forwarded traffic.

## 7. Configuration management

Terraform provisions the network, security groups and four server instances using a reusable node module and for_each.

cloud-init performs initial server configuration and installs the host firewall configuration.

Ansible applies the remaining system configuration:

- Common operating system hardening
- SSH configuration
- nftables service management
- auditd and AIDE
- AppArmor on Ubuntu
- SELinux on Rocky Linux
- Automatic security updates on public servers
- Web server and internal certificate configuration
- PostgreSQL configuration
- Centralized logging
- Restricted backup receiving and automation
- Off-node AIDE database archival

## 8. Logging and backup flows

The bastion, application and database servers send logs to logs-01 using TCP 6514.

The database server transfers backups to the restricted backup receiver on logs-01 using SSH/SFTP.

AIDE databases are collected from infrastructure servers, validated on the Ansible controller and archived off-node. The logs server's AIDE database is additionally archived on the bastion.

## 9. Infrastructure state

Terraform uses an encrypted S3 backend with state locking.

The backend is intended to keep infrastructure state separate from the source repository. State files, credentials and private keys must not be committed to Git.

## 10. Known design deviation

The current Terraform IPv6 prefix is fd80:30::/48. The assignment brief specifies fd30:30::/48.

This discrepancy must be resolved or documented as an approved deviation before final submission.
