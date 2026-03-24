# Bundle Plugin Directory Layouts

Bundle plugins use standardized directory structures that OpenClaw auto-discovers.

## Codex Bundle

```
.codex-plugin/
├── plugin.json           # Plugin manifest
├── agents/               # Agent definitions
├── skills/               # Skill files
└── tools/                # Tool definitions
```

## Claude Bundle

```
.claude-plugin/
├── plugin.json
├── agents/
├── skills/
└── tools/
```

## Cursor Bundle

```
.cursor-plugin/
├── plugin.json
├── agents/
├── skills/
└── tools/
```

## Auto-Discovery

OpenClaw scans for these directories in:
1. The workspace root
2. Configured plugin directories
3. Installed plugin locations

Place bundle directories at the root of your workspace for automatic loading.
