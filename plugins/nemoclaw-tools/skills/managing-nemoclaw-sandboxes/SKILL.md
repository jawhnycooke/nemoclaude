---
name: managing-nemoclaw-sandboxes
description: Manages NemoClaw sandbox lifecycle — launch, connect, monitor, and control sandboxed OpenClaw agents running inside OpenShell containers. Use when working with sandboxes, agent environments, NemoClaw instances, or when the user mentions launching, connecting, monitoring, or stopping agents.
---

# Managing NemoClaw Sandboxes

NemoClaw runs OpenClaw inside OpenShell sandboxed containers. All sandbox management happens from the **host** — the user's machine where Claude Code runs.

## Quick Reference

### Launch a sandbox

```bash
openclaw nemoclaw launch
```

Bootstraps OpenClaw inside an OpenShell sandbox. If a host installation is already detected, use `--force` to bypass the warning.

### Connect to a sandbox

```bash
nemoclaw <name> connect
```

Opens an interactive shell inside the running container. Once connected, you can run OpenClaw commands directly (agent, skills, plugins).

### Check sandbox health

```bash
openclaw nemoclaw status
openclaw nemoclaw status --json
```

Reports sandbox health, blueprint run state, and active inference configuration. Use `--json` for machine-readable output.

Run the bundled diagnostic script for formatted output:

```bash
bash scripts/sandbox_status.sh
```

### Stream logs

```bash
openclaw nemoclaw logs
openclaw nemoclaw logs --follow
openclaw nemoclaw logs --lines 50
```

Streams logs from blueprint execution and the sandbox. `--follow` works like `tail -f`.

### Monitor via TUI

```bash
nemoclaw term
```

Opens the OpenShell terminal dashboard. Use this for monitoring sandbox activity and approving network egress requests. Works for both local and remote instances.

## OpenShell Sandbox Operations

For lower-level sandbox management, use OpenShell CLI directly:

```bash
openshell sandbox create --name <name> --keep --no-auto-providers
openshell sandbox connect <name>
```

The `--keep` flag preserves the sandbox after the agent exits. `--no-auto-providers` prevents automatic credential injection.

## Sandbox-Side Operations

After connecting with `nemoclaw <name> connect`, these commands are available inside the container:

```bash
openclaw agent --agent main --local -m "message" --session-id <id>
openclaw tui
```

## Detailed References

**Host-side CLI commands**: See [host-commands.md](reference/host-commands.md)
**Sandbox-side CLI commands**: See [sandbox-commands.md](reference/sandbox-commands.md)
