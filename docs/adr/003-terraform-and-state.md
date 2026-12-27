# ADR 003: Terraform Modules and Remote State

- Status: Accepted
- Date: 2026-12-27

## Context

The four-server environment should be reproducible and maintainable without duplicating instance configuration.

Terraform state must be stored separately from the Git repository.

## Decision

- Use a reusable Terraform node module.
- Instantiate nodes using for_each.
- Store Terraform state in an encrypted S3 backend.
- Enable S3 state locking.
- Use cloud-init for initial instance configuration and Ansible for ongoing configuration management.

## Consequences

- Shared instance configuration is maintained in one module.
- Terraform state is stored remotely rather than committed to Git.
- Backend access and state permissions must be protected.
- Infrastructure changes can be reviewed as code.
