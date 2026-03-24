# ClawHub CLI Reference

## Installation Commands

| Command | Context | Description |
|---------|---------|-------------|
| `openclaw skills install <slug>` | SANDBOX | Install skill from ClawHub inside sandbox |
| `npx clawhub@latest install <slug>` | HOST | Install skill on host via npx |
| `openclaw skills install <slug>@<version>` | SANDBOX | Install specific version |

## Discovery Commands

| Command | Context | Description |
|---------|---------|-------------|
| `openclaw skills list` | SANDBOX | List all loaded skills |

## Configuration

Skills can be configured in `openclaw.json`:

```json5
{
  skills: {
    allowBundled: ["gemini", "peekaboo"],
    load: {
      extraDirs: ["~/Projects/agent-scripts/skills"]
    },
    install: {
      preferBrew: true,
      nodeManager: "npm"
    },
    entries: {
      "my-skill": {
        apiKey: { source: "env", provider: "default", id: "API_KEY" },
        enabled: true
      }
    }
  }
}
```

### Configuration Fields

| Field | Description |
|-------|-------------|
| `allowBundled` | List of bundled skill names to enable |
| `load.extraDirs` | Additional directories to scan for skills |
| `install.preferBrew` | Prefer Homebrew for tool installation |
| `install.nodeManager` | Package manager for Node.js dependencies |
| `entries.<name>.enabled` | Enable/disable a specific skill |
| `entries.<name>.apiKey` | API key configuration for the skill |
| `entries.<name>.env` | Environment variables to inject |

## Skill Load Locations

Priority order (highest first):
1. Workspace: `<workspace>/skills/`
2. Local/managed: `~/.openclaw/skills/`
3. Bundled: installed with OpenClaw
4. Plugin-shipped: skills bundled with plugins
