---
name: setting-up-nemoclaw-environment
description: Guides NemoClaw installation, onboarding, and initial configuration including OpenShell gateway, sandbox creation, and NVIDIA inference setup. Use when setting up NemoClaw for the first time, reconfiguring, or troubleshooting setup issues.
---

# Setting Up NemoClaw Environment

NemoClaw requires a working host environment before sandboxes can be created. All setup commands run on the **host** — the user's machine where Claude Code operates — unless otherwise noted.

## Preflight Checklist

Before running setup, verify the host meets all requirements by running the bundled preflight script:

```bash
bash scripts/preflight_check.sh
```

The script checks OS compatibility, Docker availability, Node.js/npm versions, available disk space, and RAM. It prints PASS/FAIL for each requirement and exits non-zero if any critical check fails.

## System Requirements

| Requirement | Minimum |
|-------------|---------|
| OS | Ubuntu 22.04 LTS+ (macOS supported via Docker Desktop) |
| Node.js | 20+ |
| npm | 10+ |
| Container runtime | Docker Engine, Docker Desktop, or Colima |
| CPU | 4 vCPU |
| RAM | 8 GB |
| Disk | 20 GB free |

## Setup Paths

NemoClaw provides two entry points for initial configuration. Both achieve the same end state.

### Full Automated Setup

```bash
nemoclaw setup
```

Performs the complete host-side setup sequence:

1. Installs and configures the OpenShell gateway.
2. Registers inference providers (NVIDIA by default).
3. Pulls the sandbox container image.
4. Creates the initial sandbox.

On first run, the command prompts for an NVIDIA API key and stores it in `~/.nemoclaw/credentials.json`. Subsequent runs reuse the stored key unless `--reconfigure` is passed.

### Interactive Onboard Wizard

```bash
nemoclaw onboard
```

An interactive alternative to `nemoclaw setup`. The wizard walks through each configuration step with prompts and explanations. This path is recommended for users who prefer guided setup or need to selectively configure components.

## NVIDIA API Key Configuration

NemoClaw uses the NVIDIA API for inference. A valid API key is required before sandbox agents can function.

- Obtain a key from [build.nvidia.com](https://build.nvidia.com).
- On first run of `nemoclaw setup` or `nemoclaw onboard`, the key is prompted and saved to `~/.nemoclaw/credentials.json`.
- To update the key manually, edit `~/.nemoclaw/credentials.json` or re-run setup with `--reconfigure`.
- The key is injected into sandboxes automatically via OpenShell provider configuration.

## Verification

After setup completes, verify the environment end-to-end. This requires connecting to a sandbox.

### Step 1 — Connect to the sandbox (HOST-side)

```bash
nemoclaw <name> connect
```

### Step 2 — Test inference (SANDBOX-side)

Once inside the container, run:

```bash
openclaw agent --agent main --local -m "Test inference" --session-id debug
```

A successful response from the agent confirms that the OpenShell gateway, NVIDIA inference provider, and sandbox are all configured correctly.

## Troubleshooting

For common setup failures and their fixes, see [reference/troubleshooting.md](reference/troubleshooting.md).
