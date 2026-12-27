# ADR 001: Network Segmentation

- Status: Accepted
- Date: 2026-12-27

## Context

The infrastructure requires four servers with different responsibilities and security requirements.

The database and logging servers should not be directly accessible from the public internet.

## Decision

Use one AWS VPC with separate public and private subnets.

- Bastion and application servers use the public subnet.
- Database and logging servers use the private subnet.
- The private route table has no default internet route.
- The bastion is the administrative entry point.

## Consequences

- Private servers are not directly reachable from the internet.
- Administration requires SSH ProxyJump through the bastion.
- Private servers cannot download packages directly from the internet.
- Required packages must be included in suitable server images or supplied through an approved internal mechanism.
