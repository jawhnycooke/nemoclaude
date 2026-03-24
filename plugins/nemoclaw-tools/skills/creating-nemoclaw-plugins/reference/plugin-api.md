# OpenClaw Plugin Registration API

## definePluginEntry

The main entry point for native plugins:

```typescript
import { definePluginEntry } from "@openclaw/sdk";

export default definePluginEntry({
  id: "my-plugin",
  register(api) {
    // Register capabilities here
  }
});
```

## api.registerProvider

Register a model provider:

```typescript
api.registerProvider({
  id: "my-provider",
  name: "My Model Provider",
  models: ["model-a", "model-b"],
  handler: async (request) => {
    // Handle inference request
    return { response: "..." };
  }
});
```

## api.registerTool

Register a tool the agent can invoke:

```typescript
api.registerTool({
  name: "my-tool",
  description: "Does something useful",
  parameters: {
    type: "object",
    properties: {
      input: { type: "string", description: "The input" }
    },
    required: ["input"]
  },
  handler: async ({ input }) => {
    return { result: "..." };
  }
});
```

## api.registerChannel

Register a messaging channel:

```typescript
api.registerChannel({
  id: "my-channel",
  name: "My Channel",
  handler: async (message) => {
    // Process incoming message
    // Return response to send back
  }
});
```

## Plugin CLI Commands

All run inside the sandbox after `nemoclaw <name> connect`:

| Command | Description |
|---------|-------------|
| `openclaw plugins install <npm-spec>` | Install from npm |
| `openclaw plugins install <path>` | Install from local path |
| `openclaw plugins install -l <path>` | Link for development |
| `openclaw plugins inspect <id>` | View plugin details |
| `openclaw plugins inspect <id> --json` | Machine-readable output |
| `openclaw plugins doctor` | Run diagnostics |
| `openclaw plugins enable <id>` | Enable a plugin |
| `openclaw plugins disable <id>` | Disable a plugin |
| `openclaw plugins uninstall <id>` | Remove a plugin |
| `openclaw plugins update <id>` | Update a plugin |
| `openclaw plugins update --all` | Update all plugins |
| `openclaw plugins status` | Operational summary |
| `openclaw plugins list` | Compact inventory |
