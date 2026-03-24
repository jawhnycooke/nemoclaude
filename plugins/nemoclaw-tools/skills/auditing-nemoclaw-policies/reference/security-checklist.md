# NemoClaw Policy Security Checklist

Use this checklist when auditing NemoClaw sandbox policies. Every item should be verified before deploying a policy to production.

## Filesystem

- [ ] No read-write access granted to `/etc`, `/usr`, `/lib`, or `/proc`
- [ ] Agent workspace uses `include_workdir` instead of broad path grants
- [ ] Sensitive host paths are not mounted into the sandbox
- [ ] Read-only access is used wherever write access is not strictly required

## Network

- [ ] TLS is enabled on all port 443 endpoints
- [ ] No wildcard (`*`) or overly broad hostnames in endpoint lists
- [ ] Access mode is read-only unless write access is explicitly needed
- [ ] Binaries are restricted to specific tools (not `/bin/sh` or `/bin/bash`)
- [ ] Egress is limited to known-good hostnames only

## Process

- [ ] Sandbox process runs as a non-root user (e.g., `sandbox`)
- [ ] No privilege escalation mechanisms are available inside the container

## Landlock

- [ ] Landlock configuration is present and enabled
- [ ] `best_effort` compatibility mode is set for portability across kernel versions

## Enforcement

- [ ] Enforcement mode is set to `enforce` (not `audit`) in production
- [ ] Audit mode is used only during initial policy development and testing

## Principle of Least Privilege

- [ ] Policy started from `minimal-sandbox.yaml` as a baseline
- [ ] Only the minimum required permissions have been added
- [ ] Each permission addition is documented with a justification
- [ ] No permissions were added "just in case"

## Review Cadence

- [ ] Policy is audited before each deployment
- [ ] Policy is re-audited after any runtime modification
- [ ] Policy revision history is reviewed for unexpected changes (`openshell policy list <name>` and `openshell policy get <name> --rev N`)
- [ ] Audit findings are tracked and resolved before promotion to production
