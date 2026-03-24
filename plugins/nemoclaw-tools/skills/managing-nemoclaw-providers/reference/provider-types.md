# Provider Type Reference

Detailed reference for each credential provider type supported by OpenShell. Providers inject environment variables and configuration into NemoClaw sandboxes at runtime.

## Provider Types Overview

| Type | Environment Variables | Notes |
|------|----------------------|-------|
| `claude` | `ANTHROPIC_API_KEY` | For Anthropic Claude API access. Use `--from-existing` to pull from the current shell environment. |
| `nvidia` | `NVIDIA_API_KEY` | For NVIDIA NIM and build.nvidia.com endpoints. Registered automatically by `nemoclaw onboard`. Stored in `~/.nemoclaw/credentials.json`. |
| `github` | `GITHUB_TOKEN` | For GitHub API access. Use `--from-existing` to pull from the current shell environment. |
| `openai` | `OPENAI_API_KEY`, `OPENAI_BASE_URL` | For OpenAI-compatible endpoints, including Ollama. Requires `--credential` for the key and `--config` for the base URL when targeting non-OpenAI services. |
| `generic` | User-defined key-value pairs | For any API or service. Pass arbitrary key-value pairs via `--credential`. |

## claude

Provides access to the Anthropic Claude API.

**Creation:**

```bash
openshell provider create --name my-claude --type claude --from-existing
```

**Required environment variable:** `ANTHROPIC_API_KEY` must be set in the current shell when using `--from-existing`.

**Injected into sandbox:** `ANTHROPIC_API_KEY`

## nvidia

Provides access to NVIDIA NIM inference endpoints and build.nvidia.com.

**Creation:**

```bash
openshell provider create --name my-nvidia --type nvidia --from-existing
```

This provider is registered automatically during `nemoclaw onboard`. Manual creation is only needed for additional NVIDIA credentials or custom configurations.

**Required environment variable:** `NVIDIA_API_KEY` must be set in the current shell when using `--from-existing`.

**Injected into sandbox:** `NVIDIA_API_KEY`

**Storage:** Credentials are persisted in `~/.nemoclaw/credentials.json` on the host.

## github

Provides access to the GitHub API for repository operations, issue tracking, and other GitHub services.

**Creation:**

```bash
openshell provider create --name my-github --type github --from-existing
```

To set the token inline:

```bash
GITHUB_TOKEN=ghp_xxxx openshell provider create --name my-github --type github --from-existing
```

**Required environment variable:** `GITHUB_TOKEN` must be set in the current shell when using `--from-existing`.

**Injected into sandbox:** `GITHUB_TOKEN`

## openai

Provides access to OpenAI-compatible API endpoints. This type is also used for local inference servers such as Ollama that expose an OpenAI-compatible API.

**Creation (standard OpenAI):**

```bash
openshell provider create --name my-openai --type openai --from-existing
```

**Creation (Ollama on host):**

```bash
openshell provider create --name ollama --type openai \
  --credential OPENAI_API_KEY=empty \
  --config OPENAI_BASE_URL=http://host.openshell.internal:11434/v1
```

The hostname `host.openshell.internal` resolves to the host machine from inside the sandbox. The API key is set to `empty` because Ollama does not require authentication.

**Required environment variable (standard):** `OPENAI_API_KEY` must be set in the current shell when using `--from-existing`.

**Injected into sandbox:** `OPENAI_API_KEY`, `OPENAI_BASE_URL` (if configured)

**Configuration flags:**

| Flag | Description |
|------|-------------|
| `--credential OPENAI_API_KEY=<key>` | Sets the API key explicitly |
| `--config OPENAI_BASE_URL=<url>` | Sets a custom base URL for non-OpenAI endpoints |

## generic

Provides access to any API or service by storing arbitrary key-value credential pairs.

**Creation with explicit value:**

```bash
openshell provider create --name my-service --type generic --credential API_KEY=sk-xxxx
```

**Creation with interactive prompt:**

```bash
openshell provider create --name my-service --type generic --credential API_KEY
```

When the `--credential` flag is passed without a `=value` suffix, the CLI prompts for the value interactively. This avoids storing secrets in shell history.

**Creation with multiple credentials:**

```bash
openshell provider create --name my-service --type generic \
  --credential API_KEY=sk-xxxx \
  --credential API_SECRET=secret-yyyy
```

**Injected into sandbox:** All key-value pairs provided via `--credential` are injected as environment variables.

## Common Operations

### Listing all providers

```bash
openshell provider list
```

Displays all registered providers with their names and types.

### Inspecting a provider

```bash
openshell provider get <name>
```

Shows provider type, stored credential keys (values are masked), and any configuration entries.

### Updating credentials

```bash
openshell provider update <name> --type <type> --from-existing
```

Replaces the stored credentials with the current values from the shell environment. The `--type` flag must match the provider's existing type.

### Deleting a provider

```bash
openshell provider delete <name>
```

Permanently removes the provider and its stored credentials. Sandboxes that reference this provider will lose access to the injected variables on their next restart.
