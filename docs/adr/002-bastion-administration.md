# ADR 002: Bastion-Based Administration

- Status: Accepted
- Date: 2026-12-27

## Context

Administrative SSH access must be restricted, especially for servers in the private subnet.

## Decision

Use bastion-01 as the administrative jump host.

- SSH access to the bastion is restricted to the configured management CIDR.
- Private servers accept administrative SSH from the bastion security group.
- Ansible uses SSH ProxyJump to reach private hosts.

## Consequences

- Private servers do not require public IP addresses.
- Administrative access has one controlled entry point.
- The management CIDR must remain accurate and restricted.
- Bastion availability is important for administration.
