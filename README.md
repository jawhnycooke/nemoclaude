# nemoclaude

Claude Code plugin marketplace for managing and operating [NVIDIA NemoClaw](https://www.nvidia.com/en-us/ai/nemoclaw/) sandboxed AI agents.

## Install

```bash
/plugin marketplace add jawhnycooke/nemoclaude
/plugin install nemoclaw-tools@nemoclaude
```

## What's included

The **nemoclaw-tools** plugin provides 9 skills for operating NemoClaw, which runs OpenClaw agents inside OpenShell sandboxed containers.

### Core Operations

| Skill | Description |
|-------|-------------|
| `managing-nemoclaw-sandboxes` | Launch, connect, monitor, and control sandboxed agents |
| `crafting-nemoclaw-policies` | Generate and apply YAML security policies with ready-to-use templates |
| `managing-nemoclaw-providers` | Manage credential providers (NVIDIA, Claude, GitHub, Ollama) |
| `setting-up-nemoclaw-environment` | First-time setup with preflight checks and troubleshooting |

### Development

| Skill | Description |
|-------|-------------|
| `creating-nemoclaw-skills` | Scaffold OpenClaw AgentSkills with proper structure and gating |
| `creating-nemoclaw-plugins` | Build native or bundle OpenClaw plugins |
| `discovering-nemoclaw-skills` | Search, install, and publish skills via ClawHub |

### Debugging & Security

| Skill | Description |
|-------|-------------|
| `debugging-nemoclaw-agents` | Cross-layer diagnostics across sandbox, policy, and inference |
| `auditing-nemoclaw-policies` | Security review with automated policy auditing |

## Bundled utilities

The plugin includes utility scripts that skills execute for deterministic operations:

- `validate_policy.py` — Validates OpenShell policy YAML structure and fields
- `audit_policy.py` — Audits policies for security gaps (wildcard hosts, missing TLS, sensitive paths)
- `preflight_check.sh` — Verifies system requirements before NemoClaw setup
- `sandbox_status.sh` — Quick sandbox health check with formatted output
- `full_diagnostic.sh` — Runs all host-side diagnostic checks in one pass

## Policy templates

Ready-to-use OpenShell security policies:

- `minimal-sandbox.yaml` — Locked-down baseline with no network access
- `github-api.yaml` — Read-only GitHub API access
- `npm-registry.yaml` — npm and PyPI package installation
- `development.yaml` — Permissive dev policy (not for production)

## Requirements

- [NemoClaw](https://github.com/NVIDIA/NemoClaw) installed and configured
- [OpenShell](https://github.com/nvidia/openshell) runtime
- Python 3.9+ (for validation/audit scripts)
- PyYAML (`pip install pyyaml`)

## License

MIT
