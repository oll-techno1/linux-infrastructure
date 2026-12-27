# ADR 004: Layered Host Security

- Status: Accepted
- Date: 2026-12-27

## Context

AWS security groups provide network-level filtering, but the assignment also requires host-level security controls and system hardening.

## Decision

Use AWS security groups together with host-level nftables.

Use Ansible to configure:
- SSH hardening
- auditd
- AIDE
- AppArmor on Ubuntu
- SELinux on Rocky Linux
- Centralized logging
- Off-node AIDE database archival

## Consequences

- Network access is restricted at both cloud and host levels.
- Security configuration is managed consistently through code.
- Runtime testing is required to confirm that firewall rules and security services work correctly.
- Incorrect firewall rules may interrupt legitimate communication and must be tested carefully.
