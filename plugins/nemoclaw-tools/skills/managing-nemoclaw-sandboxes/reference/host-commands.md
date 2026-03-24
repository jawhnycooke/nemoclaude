# Host-Side CLI Commands

Commands run from the user's machine (where Claude Code operates).

## NemoClaw CLI

### Getting Started

| Command | Description |
|---------|-------------|
| `nemoclaw onboard` | Interactive onboard wizard — configure inference endpoint and credentials |
| `nemoclaw setup-spark` | DGX Spark specific setup (fixes cgroup v2 + Docker) |

### Sandbox Management

| Command | Description |
|---------|-------------|
| `nemoclaw list` | List all sandboxes (shows model, provider, policies; `*` = default) |
| `nemoclaw <name> connect` | Open interactive shell inside the sandbox container |
| `nemoclaw <name> status` | Sandbox health + NIM status |
| `nemoclaw <name> logs` | Stream sandbox logs |
| `nemoclaw <name> logs --follow` | Continuous log streaming (like `tail -f`) |
| `nemoclaw <name> destroy` | Stop NIM + delete sandbox |
| `nemoclaw <name> destroy --yes` | Destroy without confirmation prompt |

### Policy Presets

| Command | Description |
|---------|-------------|
| `nemoclaw <name> policy-add` | Add a network or filesystem policy preset |
| `nemoclaw <name> policy-list` | List presets (`●` = applied) |

### Services

| Command | Description |
|---------|-------------|
| `nemoclaw status` | Show sandbox list and auxiliary service status |
| `nemoclaw start` | Start auxiliary services (Telegram bridge, Cloudflare tunnel) |
| `nemoclaw stop` | Stop all auxiliary services |

### Deploy

| Command | Description |
|---------|-------------|
| `nemoclaw deploy <instance>` | Deploy NemoClaw to a remote GPU instance via Brev |

### Monitoring

| Command | Description |
|---------|-------------|
| `nemoclaw term` | Open OpenShell TUI for monitoring and egress approval |

### Troubleshooting

| Command | Description |
|---------|-------------|
| `nemoclaw debug` | Collect diagnostics for bug reports |
| `nemoclaw debug --quick` | Quick diagnostic check |
| `nemoclaw debug --output FILE` | Save diagnostics tarball for GitHub issues |

### Cleanup

| Command | Description |
|---------|-------------|
| `nemoclaw uninstall` | Run uninstall script |
| `nemoclaw uninstall --yes` | Skip confirmation prompt |
| `nemoclaw uninstall --keep-openshell` | Leave the openshell binary installed |
| `nemoclaw uninstall --delete-models` | Remove NemoClaw-pulled Ollama models |

## OpenClaw NemoClaw Plugin Commands

When the NemoClaw plugin is registered with the host `openclaw` CLI, these commands are also available under the `openclaw nemoclaw` namespace. They may not be available on all installations (e.g., DGX Spark standalone setups where only the `nemoclaw` binary is used).

| Command | Description |
|---------|-------------|
| `openclaw nemoclaw launch` | Bootstrap OpenClaw inside an OpenShell sandbox |
| `openclaw nemoclaw launch --force` | Force launch even if host installation detected |
| `openclaw nemoclaw status` | Sandbox health, blueprint state, inference config |
| `openclaw nemoclaw status --json` | Machine-readable status output |
| `openclaw nemoclaw logs` | Stream sandbox and blueprint logs |
| `openclaw nemoclaw logs -f` | Continuous log streaming |
| `openclaw nemoclaw logs -n 100` | Show last 100 lines |
| `openclaw nemoclaw logs --run-id <id>` | Logs for a specific blueprint run |

> **Note:** If `openclaw nemoclaw` returns "unknown command", the NemoClaw plugin is not registered. Use the standalone `nemoclaw` commands above instead.

## OpenShell Sandbox Commands

| Command | Description |
|---------|-------------|
| `openshell sandbox create --name <n>` | Create a new sandbox |
| `openshell sandbox create --name <n> --keep` | Create sandbox that persists after agent exits |
| `openshell sandbox create --name <n> --no-auto-providers` | Create without automatic credential injection |
| `openshell sandbox connect <name>` | SSH into a running sandbox |
| `openshell sandbox get <name>` | Fetch sandbox details (phase, policy, config) |
| `openshell sandbox list` | List all sandboxes |
| `openshell sandbox delete <name>` | Delete a sandbox |

## OpenShell Log Commands

| Command | Description |
|---------|-------------|
| `openshell logs <name>` | View sandbox logs (default: 200 lines) |
| `openshell logs <name> --tail` | Stream live logs |
| `openshell logs <name> -n 50` | Show last 50 lines |
| `openshell logs <name> --since 5m` | Logs from last 5 minutes |
| `openshell logs <name> --source sandbox` | Filter by source (`gateway`, `sandbox`, or `all`) |
| `openshell logs <name> --level debug` | Minimum log level (`error`, `warn`, `info`, `debug`, `trace`) |

## OpenShell Policy Commands

| Command | Description |
|---------|-------------|
| `openshell policy set <name> --policy <file>` | Apply a YAML policy to a sandbox |
| `openshell policy set <name> --policy <file> --wait` | Apply and wait for confirmation |
| `openshell policy set <name> --policy <file> --wait --timeout 120` | Apply with custom timeout |
| `openshell policy get <name>` | View current active policy |
| `openshell policy list <name>` | List policy history for a sandbox |

## OpenShell Provider Commands

| Command | Description |
|---------|-------------|
| `openshell provider create --name <n> --type <t> --from-existing` | Create from existing env credentials |
| `openshell provider create --name <n> --type generic --credential KEY=val` | Create generic provider |
| `openshell provider list` | List all registered providers |
| `openshell provider get <name>` | Inspect a specific provider |
| `openshell provider update <name> --type <t> --from-existing` | Update provider credentials |
| `openshell provider delete <name>` | Remove a provider |
