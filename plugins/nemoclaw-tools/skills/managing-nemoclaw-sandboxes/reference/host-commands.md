# Host-Side CLI Commands

Commands run from the user's machine (where Claude Code operates).

## NemoClaw Standalone Binary

| Command | Description |
|---------|-------------|
| `nemoclaw setup` | Full host-side setup: OpenShell gateway, providers, sandbox image, sandbox creation |
| `nemoclaw onboard` | Interactive onboard wizard (alternative to setup) |
| `nemoclaw <name> connect` | Open interactive shell inside the sandbox container |
| `nemoclaw deploy <instance>` | Deploy NemoClaw to a remote GPU instance via Brev |
| `nemoclaw term` | Open OpenShell TUI for monitoring and egress approval |

## NemoClaw Plugin Commands

Run via the OpenClaw CLI under the `openclaw nemoclaw` namespace:

| Command | Description |
|---------|-------------|
| `openclaw nemoclaw launch` | Bootstrap OpenClaw inside an OpenShell sandbox |
| `openclaw nemoclaw launch --force` | Force launch even if host installation detected |
| `openclaw nemoclaw status` | Sandbox health, blueprint state, inference config |
| `openclaw nemoclaw status --json` | Machine-readable status output |
| `openclaw nemoclaw logs` | Stream sandbox and blueprint logs |
| `openclaw nemoclaw logs --follow` | Continuous log streaming (like `tail -f`) |
| `openclaw nemoclaw logs --lines N` | Show last N lines of logs |

## OpenShell Sandbox Commands

| Command | Description |
|---------|-------------|
| `openshell sandbox create --name <n>` | Create a new sandbox |
| `openshell sandbox create --name <n> --keep` | Create sandbox that persists after agent exits |
| `openshell sandbox create --name <n> --no-auto-providers` | Create without automatic credential injection |
| `openshell sandbox connect <name>` | SSH into a running sandbox |
| `openshell logs <name> --tail` | Monitor sandbox activity logs |

## OpenShell Policy Commands

| Command | Description |
|---------|-------------|
| `openshell policy set <name> --policy <file>` | Apply a YAML policy to a sandbox |
| `openshell policy set <name> --policy <file> --wait` | Apply and wait for confirmation |
| `openshell policy set <name> --policy <file> --wait --timeout 120` | Apply with custom timeout |
| `openshell policy get <name>` | View current active policy |
| `openshell policy get <name> --rev N` | Inspect a specific policy revision |

## OpenShell Provider Commands

| Command | Description |
|---------|-------------|
| `openshell provider create --name <n> --type <t> --from-existing` | Create from existing env credentials |
| `openshell provider create --name <n> --type generic --credential KEY=val` | Create generic provider |
| `openshell provider list` | List all registered providers |
| `openshell provider get <name>` | Inspect a specific provider |
| `openshell provider update <name> --type <t> --from-existing` | Update provider credentials |
| `openshell provider delete <name>` | Remove a provider |
