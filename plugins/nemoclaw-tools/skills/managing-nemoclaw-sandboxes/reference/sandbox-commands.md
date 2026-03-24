# Sandbox-Side CLI Commands

Commands run **inside** the NemoClaw container after connecting with `nemoclaw <name> connect`.

## Agent Interaction

| Command | Description |
|---------|-------------|
| `openclaw agent --agent main --local -m "message" --session-id <id>` | Send a message to the agent |
| `openclaw tui` | Launch interactive chat interface |

## Skill Management

| Command | Description |
|---------|-------------|
| `openclaw skills list` | List all loaded skills |
| `openclaw skills install <slug>` | Install a skill from ClawHub |

## Plugin Management

| Command | Description |
|---------|-------------|
| `openclaw plugins list` | Compact inventory of installed plugins |
| `openclaw plugins inspect <id>` | Deep detail on a specific plugin |
| `openclaw plugins inspect <id> --json` | Machine-readable plugin detail |
| `openclaw plugins status` | Operational summary of all plugins |
| `openclaw plugins doctor` | Run diagnostics on plugin health |
| `openclaw plugins install <npm-spec>` | Install plugin from npm |
| `openclaw plugins install <path>` | Install plugin from local path |
| `openclaw plugins install -l <path>` | Link plugin for development (no copy) |
| `openclaw plugins update <id>` | Update a specific plugin |
| `openclaw plugins update --all` | Update all plugins |
| `openclaw plugins enable <id>` | Enable a disabled plugin |
| `openclaw plugins disable <id>` | Disable a plugin |
| `openclaw plugins uninstall <id>` | Remove a plugin |
| `openclaw plugins marketplace list <marketplace>` | Browse marketplace plugins |
